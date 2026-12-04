{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  alsa-lib,
}:

stdenv.mkDerivation rec {
  pname = "wildmidi";
  version = "0.5.1";

  src = fetchFromGitHub {
    owner = "Mindwerks";
    repo = "wildmidi";
    tag = "${pname}-${version}";
    sha256 = "sha256-pJKRXsEGWP6wEU7m7xRZ+BeM1gsCJdbZkfbxKa25JEg=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  buildInputs = lib.optionals stdenv.buildPlatform.isLinux [
    alsa-lib
    stdenv.cc.libc
  ];

  preConfigure = ''
    substituteInPlace src/wildmidi.pc.in \
      --replace '$'{exec_prefix}/@CMAKE_INSTALL_LIBDIR@ @CMAKE_INSTALL_FULL_LIBDIR@ \
      --replace '$'{exec_prefix}/@CMAKE_INSTALL_INCLUDEDIR@ @CMAKE_INSTALL_FULL_INCLUDEDIR@
  '';

  meta = {
    description = "Software MIDI player and library";
    mainProgram = "wildmidi";
    homepage = "https://wildmidi.sourceforge.net/";
    license = lib.licenses.lgpl3;
    platforms = lib.platforms.unix;
  };
}
