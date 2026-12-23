{
  stdenv,
  lib,
  fetchFromGitHub,
  cmake,
  bzip2,
  curl,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cfitsio";
  version = "4.8.0";

  src = fetchFromGitHub {
    owner = "HEASARC";
    repo = "cfitsio";
    tag = "cfitsio-${finalAttrs.version}";
    hash = "sha256-hErxE8c1+GVEVS1CUVESGYw5sw5ctl/N2+DR8ZDDehU=";
  };

  outputs = [
    "bin"
    "dev"
    "out"
  ];

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  buildInputs = [
    bzip2
    curl
    zlib
  ];

  cmakeEntries = {
    USE_PTHREADS = true;
    TESTS = false;
    UTILS = true;
    USE_BZIP2 = true;
  };

  hardeningDisable = [ "format" ];

  meta = {
    homepage = "https://heasarc.gsfc.nasa.gov/docs/software/fitsio/";
    description = "Library for reading and writing FITS data files";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
})
