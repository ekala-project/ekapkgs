{
  lib,
  stdenv,
  cmake,
  fetchFromGitHub,
  fetchpatch,
  elfutils,
  libpcap,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "dynamips";
  version = "0.2.26";

  src = fetchFromGitHub {
    owner = "GNS3";
    repo = "dynamips";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qLoHfliO6ejCM1icdIpN9md9VV5B3ndrMWdNybDH5D4=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  buildInputs = [
    elfutils
    libpcap
  ];

  cmakeFlags = [
    (lib.cmakeFeature "DYNAMIPS_CODE" "stable")
  ];

  meta = {
    description = "Cisco router emulator";
    homepage = "https://github.com/GNS3/dynamips";
    changelog = "https://github.com/GNS3/dynamips/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl2Plus;
    mainProgram = "dynamips";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
