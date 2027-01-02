{
  lib,
  stdenv,
  cmake,
  pkg-config,
  fetchFromGitHub,
  libmodbus,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mbpoll";
  version = "1.5.11";

  src = fetchFromGitHub {
    owner = "epsilonrt";
    repo = "mbpoll";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rL1iUDtHSSJlVQJFNj9eqsAolSAV+/ZbvrapdFOSLIA=";
  };

  buildInputs = [ libmodbus ];

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
  ];

  meta = {
    description = "Command line utility to communicate with ModBus slave (RTU or TCP)";
    homepage = "https://epsilonrt.fr";
    license = lib.licenses.gpl3;
    mainProgram = "mbpoll";
    platforms = lib.platforms.linux;
  };
})
