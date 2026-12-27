{
  lib,
  stdenv,
  callPackage,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  alsa-lib,
  bubblewrap,
  clang,
  cmake,
  gitMinimal,
  gstreamer,
  libcap,
  llvmPackages,
  libopus,
  linkFarm,
  lld,
  oniguruma,
  pkg-config,
  openssl,
  ps,
  replaceVars,
  ripgrep,
  sqlite,
  versionCheckHook,
  writeText,
  zstd,
  installShellCompletions ? stdenv.buildPlatform.canExecute stdenv.hostPlatform,
}:
let
  inherit (llvmPackages) libclang;
  hashes = lib.importJSON ./hashes.json;
  librusty_v8 = (callPackage ./rusty-v8.nix { }) hashes.librusty_v8;
  supportsVoice =
    stdenv.hostPlatform.isDarwin || (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isGnu);
  voiceRuntimeRoots = [
    (lib.getLib gstreamer)
    (lib.getLib gstreamer.plugins-base)
    (lib.getLib gstreamer.plugins-good)
  ];
  # Voice loads a fixed package-relative runtime, ignoring GStreamer discovery.
  voiceRuntime =
    let
      pluginDirectory = if stdenv.hostPlatform.isDarwin then "plugins" else "lib/gstreamer-1.0";
      pluginSuffix = stdenv.hostPlatform.extensions.sharedLibrary;
      plugin = package: name: {
        path = "${lib.getLib package}/lib/gstreamer-1.0/libgst${name}${pluginSuffix}";
        name = "${pluginDirectory}/libgst${name}${pluginSuffix}";
      };
      coreSuffix = if stdenv.hostPlatform.isDarwin then "0.dylib" else "so.0";
    in
    linkFarm "codex-voice-runtime" [
      {
        path = "${lib.getLib gstreamer}/lib/libgstreamer-1.0.${coreSuffix}";
        name = "lib/libgstreamer-1.0.${coreSuffix}";
      }
      (plugin gstreamer "coreelements")
      (plugin gstreamer.plugins-base "app")
      (plugin gstreamer.plugins-base "audioconvert")
      (plugin gstreamer.plugins-base "audioresample")
      (plugin gstreamer.plugins-base "opus")
      (plugin gstreamer.plugins-good "rtp")
      (plugin gstreamer.plugins-good "rtpmanager")
    ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "codex";
  inherit (hashes) version buildCommit cargoHash;

  src = fetchFromGitHub {
    owner = "openai";
    repo = "codex";
    rev = finalAttrs.buildCommit;
    inherit (hashes) hash;
  };

  sourceRoot = "${finalAttrs.src.name}/codex-rs";

  # Link the system Opus library through OPUS_LIB_DIR.
  cargoDeps =
    (rustPlatform.fetchCargoVendor {
      inherit (finalAttrs)
        pname
        version
        src
        sourceRoot
        ;
      hash = finalAttrs.cargoHash;
    }).overrideAttrs
      (previousAttrs: {
        buildCommand = previousAttrs.buildCommand + ''
          chmod +w "$out/source-registry-0/opusic-sys-0.7.5/Cargo.toml"
          substituteInPlace "$out/source-registry-0/opusic-sys-0.7.5/Cargo.toml" \
            --replace-fail 'default = ["bundled"]' 'default = []'
        '';
      });

  # Match upstream's release build for the codex binary, plus its
  # codex-code-mode-host runtime companion for out-of-process V8 execution.
  cargoBuildFlags = [
    "--package"
    "codex-cli"
    "--package"
    "codex-code-mode-host"
  ]
  ++ lib.optionals supportsVoice [
    "--package"
    "codex-voice-host"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;

  patches = [
    # Allow declared store links through daemon package validation.
    (replaceVars ./nix-package-layout.patch {
      ps = lib.getExe ps;
      packageLinkRoots = lib.concatStringsSep ":" (
        [ (toString (lib.getBin ripgrep)) ]
        ++ lib.optionals stdenv.hostPlatform.isLinux [ (toString (lib.getBin bubblewrap)) ]
        ++ lib.optionals supportsVoice (map toString voiceRuntimeRoots)
      );
    })
  ]
  ++ lib.optionals supportsVoice [
    # Likewise for the voice loader, independently of daemon mode.
    (replaceVars ./nix-voice-runtime.patch {
      voiceRuntimeRoots = lib.concatStringsSep ":" (map toString voiceRuntimeRoots);
    })
  ]
  ++ [
    # https://github.com/openai/codex/issues/48195
    ./no-daemon_auto_start.patch
  ];

  postPatch = ''
    substituteInPlace Cargo.toml \
      --replace-fail 'lto = "thin"' "" \
      --replace-fail 'codegen-units = 4' "" \
      --replace-fail 'debug = "line-tables-only"' 'debug = "none"'
  '';

  preBuild = ''
    if [ "$NIX_BUILD_CORES" -gt 8 ]; then
      export NIX_BUILD_CORES=8
    fi
  '';

  nativeBuildInputs = [
    clang
    cmake
    gitMinimal
    installShellFiles
    pkg-config
  ];

  buildInputs = [
    libclang
    oniguruma
    openssl
    sqlite
    zstd
  ]
  ++ lib.optionals supportsVoice [
    gstreamer
    gstreamer.plugins-base
    gstreamer.plugins-good
    libopus
  ]
  ++ lib.optionals (supportsVoice && stdenv.hostPlatform.isLinux) [
    alsa-lib
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libcap
  ];

  # NOTE: set LIBCLANG_PATH so bindgen can locate libclang, and adjust
  # warning-as-error flags to avoid known false positives (GCC's
  # stringop-overflow in BoringSSL's a_bitstr.cc) while keeping Clang's
  # character-conversion warning-as-error disabled.
  env = {
    CODEX_BUILD_COMMIT = finalAttrs.buildCommit;
    LIBCLANG_PATH = "${lib.getLib libclang}/lib";
    NIX_CFLAGS_COMPILE = toString (
      lib.optionals stdenv.cc.isGNU [
        "-Wno-error=stringop-overflow"
      ]
      ++ lib.optionals stdenv.cc.isClang [
        "-Wno-error=character-conversion"
      ]
    );
    RUSTY_V8_ARCHIVE = librusty_v8;
    RUSTY_V8_SRC_BINDING_PATH = librusty_v8.srcBinding;
    STABLE_GIT_COMMIT = finalAttrs.buildCommit;
  }
  // lib.optionalAttrs supportsVoice {
    OPUS_LIB_DIR = "${lib.getLib libopus}/lib";
  }
  // lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    # Link with lld on Darwin. nixpkgs' classic open-source ld64 fails to insert
    # ARM64 branch thunks for this binary, producing `b(l) ARM64 branch out of range`.
    NIX_CFLAGS_LINK = "-fuse-ld=${lib.getExe' lld "ld64.lld"}";
  };

  # codex-voice-host is moved out of bin/ before fixup; strip it too, or its
  # debug info keeps gcc and glibc.dev in the runtime closure.
  stripDebugList = [
    "bin"
    "codex-resources"
  ];

  # Metadata enables voice package discovery even without a daemon.
  # Patch ps and package rg/bwrap directly: a wrapper fails the daemon's
  # staged-vs-running executable content check.
  postInstall = ''
    install -Dm444 \
      ${
        writeText "codex-package.json" (
          builtins.toJSON {
            layoutVersion = 1;
            version = finalAttrs.version;
            target = stdenv.hostPlatform.rust.rustcTarget;
            variant = "codex";
            entrypoint = "bin/codex";
            resourcesDir = "codex-resources";
          }
        )
      } \
      $out/codex-package.json

    # Daemon validation requires packaged rg/bwrap despite their PATH fallback.
    install -d $out/codex-path
    ln -s ${lib.getExe ripgrep} $out/codex-path/rg
  ''
  + lib.optionalString stdenv.hostPlatform.isLinux ''
    install -d $out/codex-resources
    ln -s ${lib.getExe bubblewrap} $out/codex-resources/bwrap
  ''
  + lib.optionalString supportsVoice ''
    install -d $out/codex-resources/voice/bin
    mv $out/bin/codex-voice-host $out/codex-resources/voice/bin/
    cp -a ${voiceRuntime}/. $out/codex-resources/voice/
  ''
  + lib.optionalString installShellCompletions ''
    installShellCompletion --cmd codex \
      --bash <($out/bin/codex completion bash) \
      --fish <($out/bin/codex completion fish) \
      --zsh <($out/bin/codex completion zsh)
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  # The repo also tags rusty-v8-vX releases; only track rust-vX.Y.Z CLI releases
  passthru.ekapkgs-update.version-regex = "^rust-v([0-9]+\\.[0-9]+\\.[0-9]+)$";

  meta = {
    description = "OpenAI Codex CLI - a coding agent that runs locally on your computer";
    homepage = "https://github.com/openai/codex";
    changelog = "https://github.com/openai/codex/releases/tag/rust-v${finalAttrs.version}";
    sourceProvenance = [
      lib.sourceTypes.fromSource
      lib.sourceTypes.binaryNativeCode
    ];
    license = lib.licenses.asl20;
    mainProgram = "codex";
    platforms = builtins.attrNames hashes.librusty_v8.hashes;
  };
})
