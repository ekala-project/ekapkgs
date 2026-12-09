{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "par2cmdline";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "Parchive";
    repo = "par2cmdline";
    tag = "v${finalAttrs.version}";
    hash = "sha256-C5iS/ZscoNHdwIMnoEUPYvRy2M4y21n/2f7KmdrzObc=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  doCheck = true;

  meta = {
    homepage = "https://github.com/Parchive/par2cmdline";
    description = "PAR 2.0 compatible file verification and repair tool";
    longDescription = ''
      par2cmdline is a program for creating and using PAR2 files to detect
      damage in data files and repair them if necessary. It can be used with
      any kind of file.
    '';
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.all;
  };
})
