{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "serialdv";
  version = "1.2.1";

  src = fetchFromGitHub {
    owner = "f4exb";
    repo = "serialdv";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-ziDtd7XoDHtUKRxlVgPTQ0FJPrvSY05OCgcaBPncxQs=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  meta = {
    description = "C++ Minimal interface to encode and decode audio with AMBE3000 based devices in packet mode over a serial link";
    mainProgram = "dvtest";
    homepage = "https://github.com/f4exb/serialdv";
    platforms = lib.platforms.unix;
    license = lib.licenses.gpl3;
  };
})
