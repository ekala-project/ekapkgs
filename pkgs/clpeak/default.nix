{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ocl-icd,
  opencl-clhpp,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "clpeak";
  version = "3.1.1";

  src = fetchFromGitHub {
    owner = "krrishnarraj";
    repo = "clpeak";
    tag = finalAttrs.version;
    fetchSubmodules = true;
    hash = "sha256-u1sy54r4ajU2v8vZbFRtptkAZfnhcqbHYcQH/3YA7L8=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  buildInputs = [
    ocl-icd
    opencl-clhpp
  ];

  cmakeEntries = {
    CLPEAK_ENABLE_CPU = false;
  };

  meta = {
    description = "Tool which profiles OpenCL devices to find their peak capacities";
    homepage = "https://github.com/krrishnarraj/clpeak/";
    license = lib.licenses.asl20;
    mainProgram = "clpeak";
    platforms = lib.platforms.unix;
  };
})
