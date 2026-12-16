{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cmark-gfm";
  version = "0.29.0.gfm.14";

  src = fetchFromGitHub {
    owner = "github";
    repo = "cmark-gfm";
    tag = finalAttrs.version;
    hash = "sha256-Y4BXjrvTDCV/vO6ThyCFAhRwNG6BAzhprNu9x5XVcTs=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  doCheck = true;

  meta = {
    description = "GitHub's fork of cmark, a CommonMark parsing and rendering library and program in C";
    mainProgram = "cmark-gfm";
    homepage = "https://github.com/github/cmark-gfm";
    changelog = "https://github.com/github/cmark-gfm/raw/${finalAttrs.version}/changelog.txt";
    platforms = lib.platforms.unix;
    license = lib.licenses.bsd2;
  };
})
