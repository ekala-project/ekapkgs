{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "valijson";
  version = "1.1.5";

  src = fetchFromGitHub {
    owner = "tristanpenman";
    repo = "valijson";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xcmusREbcOc2O4WVsQtXD2sRFlbeJLjtnnZbHf7TCxg=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  meta = {
    description = "Header-only C++ library for JSON Schema validation, with support for many popular parsers";
    homepage = "https://github.com/tristanpenman/valijson";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.all;
  };
})
