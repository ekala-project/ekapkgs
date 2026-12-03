{
  lib,
  stdenv,
  fetchFromGitHub,
  clang,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "highs";
  version = "1.16.1";

  src = fetchFromGitHub {
    owner = "ERGO-Code";
    repo = "HiGHS";
    tag = "v${finalAttrs.version}";
    hash = "sha256-MC+8CG2P1UDfAm0mwdr7NTCS6Bs2rsB0622kKMJk83A=";
  };

  strictDeps = true;

  doInstallCheck = true;

  nativeBuildInputs = [
    clang
    cmake
    cmake.configurePhaseHook
  ];

  meta = {
    homepage = "https://github.com/ERGO-Code/HiGHS";
    description = "Linear optimization software";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    mainProgram = "highs";
  };
})
