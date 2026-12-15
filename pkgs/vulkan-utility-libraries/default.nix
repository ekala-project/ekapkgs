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
  version = "1.4.313.0";

  src = fetchFromGitHub {
    owner = "KhronosGroup";
    repo = "Vulkan-Utility-Libraries";
    tag = "vulkan-sdk-${finalAttrs.version}";
    hash = "sha256-MmC4UVa9P/0h7r8IBp1LhP9EztwyZv/ASWKKj8Gk1T8=";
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
