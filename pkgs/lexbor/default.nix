{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "lexbor";
  version = "3.0.1";

  src = fetchFromGitHub {
    owner = "lexbor";
    repo = "lexbor";
    rev = "v${finalAttrs.version}";
    hash = "sha256-s3+1bTry5BVFBx61hh0tknYUITwv0lFhnzGMzB3jOc8=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  meta = {
    description = "Open source HTML Renderer library";
    homepage = "https://github.com/lexbor/lexbor";
    changelog = "https://github.com/lexbor/lexbor/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.asl20;
    mainProgram = "lexbor";
    platforms = lib.platforms.all;
  };
})
