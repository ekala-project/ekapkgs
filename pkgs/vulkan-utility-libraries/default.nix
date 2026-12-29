{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  python3,
  vulkan-headers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "vulkan-utility-libraries";
  version = "1.4.370.0";

  src = fetchFromGitHub {
    owner = "KhronosGroup";
    repo = "Vulkan-Utility-Libraries";
    tag = "vulkan-sdk-${finalAttrs.version}";
    hash = "sha256-31Rjnfr+oixRbp37SUTsUaug2J3EY/86b4ddUIQGJaI=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    python3
  ];

  buildInputs = [ vulkan-headers ];

  # Only follow Vulkan SDK release tags (not the per-headers-update vX.Y.Z tags);
  # versions must stay in lockstep with vulkan-headers/vulkan-loader from corepkgs
  passthru.ekapkgs-update.version-regex = "^vulkan-sdk-([0-9]+\\.[0-9]+\\.[0-9]+\\.[0-9]+)$";

  meta = {
    description = "Set of utility libraries for Vulkan";
    homepage = "https://github.com/KhronosGroup/Vulkan-Utility-Libraries";
    platforms = lib.platforms.all;
    license = lib.licenses.asl20;
  };
})
