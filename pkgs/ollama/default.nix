{
  lib,
  buildGoModule,
  fetchFromGitHub,
  stdenv,
  makeBinaryWrapper,
  addDriverRunpath,
  cmake,
  gitMinimal,
  writableTmpDirAsHomeHook,

  # vulkan
  vulkan-headers,
  vulkan-loader,
  spirv-headers,
  shaderc,

  # cuda
  cudaPackages,
  cudaArches ? cudaPackages.flags.realArches or [ ],

  config,
  # one of `[ null false "vulkan" "cuda" "rocm" ]`
  # null falls back to `config.cudaSupport`, false forces the CPU-only build.
  acceleration ? null,
}:

assert lib.assertOneOf "acceleration" acceleration [
  null
  false
  "vulkan"
  "cuda"
  "rocm"
];

let
  enableCuda =
    stdenv.hostPlatform.isLinux
    && (acceleration == "cuda" || (acceleration == null && config.cudaSupport or false));
  enableVulkan = stdenv.hostPlatform.isLinux && acceleration == "vulkan";
  enableGpu = enableCuda || enableVulkan;

  cudaLibs = with cudaPackages; [
    cuda_cudart
    libcublas
    cccl
    cuda_nvml_dev # nvml.h
  ];

  vulkanLibs = [
    vulkan-headers
    vulkan-loader
  ];

  # ollama selects its CMake preset by CUDA major version (cuda_v12 / cuda_v13)
  cudaMajorVersion = lib.versions.major cudaPackages.cuda_cudart.version;

  # Strip the `sm_` prefix: CMAKE_CUDA_ARCHITECTURES wants bare numbers
  cudaArchitectures = lib.concatMapStringsSep ";" (lib.removePrefix "sm_") cudaArches;

  # Since 0.30 ollama no longer vendors llama.cpp. It is fetched with CMake
  # FetchContent at the tag in LLAMA_CPP_VERSION, so pre-stage it to keep the
  # sandboxed build offline.
  llamaCppVersion = "b11232";
  llamaCppSrc = fetchFromGitHub {
    owner = "ggml-org";
    repo = "llama.cpp";
    tag = llamaCppVersion;
    hash = "sha256-2+yobqi5pOI8FyMK2StFIWAOLR2JgQGh/7gX6o4k8JU=";
  };

  # OLLAMA_LLAMA_BACKENDS selects the extra GPU runners built next to the
  # always-built CPU runner (see cmake/local.cmake).
  llamaBackend =
    if enableCuda then
      "cuda_v${cudaMajorVersion}"
    else if enableVulkan then
      "vulkan"
    else
      null;

  goBuild =
    if enableCuda then
      buildGoModule.override { stdenv = cudaPackages.backendStdenv; }
    else
      buildGoModule;
in
if acceleration == "rocm" then
  throw "ollama: acceleration = \"rocm\" is not supported in ekapkgs yet (rocmPackages is not packaged)"
else
  goBuild (finalAttrs: {
    pname = "ollama";
    version = "0.35.1";

    src = fetchFromGitHub {
      owner = "ollama";
      repo = "ollama";
      tag = "v${finalAttrs.version}";
      hash = "sha256-5qJyJhqL/Zhfq2s/Z3x5Sq0GFgBai812cQkgNq82nm4=";
      fetchSubmodules = true;
    };

    vendorHash = "sha256-NJjr949bcFvJvdcMDp6DmIa/QkpjfBXZNwPOtTZH09c=";

    env = lib.optionalAttrs enableCuda { CUDA_PATH = "${lib.getBin cudaPackages.cuda_nvcc}"; };

    nativeBuildInputs = [
      cmake
      gitMinimal
    ]
    ++ lib.optionals enableGpu [ makeBinaryWrapper ]
    ++ lib.optionals enableCuda [
      cudaPackages.cuda_nvcc
      addDriverRunpath
    ]
    ++ lib.optionals enableVulkan [
      # glslc compiles the ggml-vulkan shaders
      shaderc
      # ggml-vulkan does `find_package(SPIRV-Headers REQUIRED)`
      spirv-headers
    ];

    buildInputs = lib.optionals enableCuda cudaLibs ++ lib.optionals enableVulkan vulkanLibs;

    postPatch = ''
      # replace inaccurate version number with actual release version
      substituteInPlace version/version.go \
        --replace-fail 0.0.0 '${finalAttrs.version}'

      # Integration tests for CLI launchers that install tools via npm
      rm cmd/launch/*_test.go

      # Desktop app, not part of the server build
      rm -r app

      if [[ ${llamaCppVersion} != $(cat LLAMA_CPP_VERSION) ]]; then
        echo "llama.cpp version mismatch, expected ${llamaCppVersion}, found $(cat LLAMA_CPP_VERSION)"
        exit 1
      fi

      # Pre-stage llama.cpp and apply ollama's compat patches. With
      # FETCHCONTENT_SOURCE_DIR_LLAMA_CPP set, the superbuild skips patching.
      ollamaSrc=$PWD
      cp -r ${llamaCppSrc} $TMPDIR/llama-cpp-src
      chmod -R +w $TMPDIR/llama-cpp-src
      ( cd $TMPDIR/llama-cpp-src && \
        cmake -DPATCH_DIR=$ollamaSrc/llama/compat \
          -P $ollamaSrc/cmake/apply-git-patches.cmake )
    '';

    overrideModAttrs = _: _: {
      # don't build llama.cpp while fetching Go modules
      preBuild = "";
    };

    # Build the llama-server runner and the ggml backend libraries
    # (libggml-base, libggml-cpu-* variants and optional GPU backends) into
    # build/lib/ollama. buildGoModule then builds the ollama binary itself.
    preBuild = ''
      ${lib.optionalString enableVulkan ''
        # Exported (rather than passed as flags) so they reach the nested
        # ExternalProject build. ggml-vulkan does not link the
        # SPIRV-Headers target, so its include dir must be added explicitly.
        export CMAKE_PREFIX_PATH="${spirv-headers}''${CMAKE_PREFIX_PATH:+:$CMAKE_PREFIX_PATH}"
        export NIX_CFLAGS_COMPILE="-isystem ${spirv-headers}/include $NIX_CFLAGS_COMPILE"
      ''}
      cmake -S . -B build \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_SKIP_BUILD_RPATH=ON \
        -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON \
        -DFETCHCONTENT_SOURCE_DIR_LLAMA_CPP="$TMPDIR/llama-cpp-src" \
        -DOLLAMA_MLX_BACKENDS="" \
        ${lib.optionalString (llamaBackend != null) "-DOLLAMA_LLAMA_BACKENDS=${llamaBackend}"} \
        ${lib.optionalString enableCuda "-DCMAKE_CUDA_ARCHITECTURES='${cudaArchitectures}'"}

      cmake --build build -j $NIX_BUILD_CORES \
        --target ollama-llama-server-local \
        ${lib.optionalString (llamaBackend != null) "--target ollama-llama-server-${llamaBackend}"}
    '';

    ldflags = [
      "-s"
      "-w"
      "-X=github.com/ollama/ollama/version.Version=${finalAttrs.version}"
      "-X=github.com/ollama/ollama/server.mode=release"
    ];

    subPackages = [ "." ];

    nativeCheckInputs = [ writableTmpDirAsHomeHook ];

    checkFlags =
      let
        skippedTests = [
          # Writes to $HOME
          "TestPushHandler/unauthorized_push"
          # Requires network access to install npm packages
          "TestPiRun_InstallAndWebSearchLifecycle"
        ];
      in
      [ "-skip=^${lib.concatStringsSep "$|^" skippedTests}$" ];

    # ollama looks for the runner and ggml backends in ../lib/ollama
    postInstall = ''
      mkdir -p $out/lib
      cp -r build/lib/ollama $out/lib/
    '';

    # The nested llama.cpp build doesn't inherit CMAKE_SKIP_BUILD_RPATH, so
    # drop build-dir RPATH entries; keep $ORIGIN and /nix/store paths.
    preFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
      find $out/lib/ollama -type f \( -name '*.so' -o -name '*.so.*' -o -name 'llama-*' \) \
        -exec patchelf --shrink-rpath --allowed-rpath-prefixes /nix/store {} +
    '';

    postFixup =
      lib.optionalString enableCuda ''
        find $out/lib/ollama -type f -name '*.so' -exec addDriverRunpath {} \;
      ''
      # The GPU driver (libcuda / Vulkan ICDs) lives outside the store
      + lib.optionalString enableGpu ''
        wrapProgram $out/bin/ollama \
          --suffix LD_LIBRARY_PATH : '${addDriverRunpath.driverLink}/lib' \
          ${lib.optionalString enableCuda "--suffix LD_LIBRARY_PATH : '${lib.makeLibraryPath (map lib.getLib cudaLibs)}'"} \
          ${lib.optionalString enableVulkan "--suffix LD_LIBRARY_PATH : '${
            lib.makeLibraryPath [ vulkan-loader ]
          }'"}
      '';

    passthru = {
      inherit acceleration llamaCppSrc llamaCppVersion;
    };

    meta = {
      description =
        "Get up and running with large language models locally"
        + lib.optionalString enableCuda ", using CUDA for NVIDIA GPU acceleration"
        + lib.optionalString enableVulkan ", using Vulkan for generic GPU acceleration";
      homepage = "https://ollama.com";
      changelog = "https://github.com/ollama/ollama/releases/tag/v${finalAttrs.version}";
      license = lib.licenses.mit;
      mainProgram = "ollama";
      platforms = if enableGpu then lib.platforms.linux else lib.platforms.unix;
    };
  })
