{
  lib,
  callPackage,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  python3,
  jq,
  glslang,
  libffi,
  libx11,
  libxau,
  libxcb,
  libxdmcp,
  libxrandr,
  spirv-headers,
  spirv-tools,
  vulkan-headers,
  vulkan-utility-libraries,
  wayland,
}:

let
  robin-hood-hashing = callPackage ./robin-hood-hashing.nix { };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "vulkan-validation-layers";
  version = "1.4.357.0";

  src = fetchFromGitHub {
    owner = "KhronosGroup";
    repo = "Vulkan-ValidationLayers";
    rev = "vulkan-sdk-${finalAttrs.version}";
    hash = "sha256-AO1ci608M6CoCrPR6UI2ZjCRlyzOeN8lkimZZODazb0=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
    python3
    jq
  ];

  buildInputs = [
    glslang
    robin-hood-hashing
    spirv-headers
    spirv-tools
    vulkan-headers
    vulkan-utility-libraries
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libx11
    libxau
    libxdmcp
    libxrandr
    libffi
    libxcb
    wayland
  ];

  cmakeEntries = {
    BUILD_LAYER_SUPPORT_FILES = true;
    UPDATE_DEPS = false;
  };

  cmakeFlags = [
    "-Wno-dev"
  ];

  # Tests require access to vulkan-compatible GPU

  separateDebugInfo = true;

  preFixup = ''
    for f in "$out"/share/vulkan/explicit_layer.d/*.json "$out"/share/vulkan/implicit_layer.d/*.json; do
      jq <"$f" >tmp.json ".layer.library_path = \"$out/lib/\" + .layer.library_path"
      mv tmp.json "$f"
    done
  '';

  # Only follow Vulkan SDK release tags (not the per-headers-update vX.Y.Z tags);
  # versions must stay in lockstep with vulkan-headers/vulkan-loader from corepkgs
  passthru.ekapkgs-update.version-regex = "^vulkan-sdk-([0-9]+\\.[0-9]+\\.[0-9]+\\.[0-9]+)$";

  meta = {
    description = "Official Khronos Vulkan validation layers";
    homepage = "https://github.com/KhronosGroup/Vulkan-ValidationLayers";
    platforms = lib.platforms.all;
    license = lib.licenses.asl20;
  };
})
