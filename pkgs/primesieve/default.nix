{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "primesieve";
  version = "13.0";

  src = fetchFromGitHub {
    owner = "kimwalisch";
    repo = "primesieve";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hwHtQ6cS0TNeA1eUaJAQNP0C/ryWXloJojnp5ZtysgQ=";
  };

  outputs = [
    "out"
    "dev"
    "lib"
    "man"
  ];

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  strictDeps = true;

  meta = {
    homepage = "https://primesieve.org/";
    description = "Fast C/C++ prime number generator";
    changelog = "https://github.com/kimwalisch/primesieve/blob/${finalAttrs.src.rev}/ChangeLog";
    license = lib.licenses.bsd2;
    mainProgram = "primesieve";
    platforms = lib.platforms.unix;
  };
})
