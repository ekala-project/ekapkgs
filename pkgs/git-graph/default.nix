{
  lib,
  rustPlatform,
  fetchFromGitHub,
  stdenv,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "git-graph";
  version = "0.9.1";

  src = fetchFromGitHub {
    owner = "git-bahn";
    repo = "git-graph";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6p3hPOAqGDufDHG9oi2BdxtqB/g5ecl9gpZxAY6bTV8=";
  };

  cargoHash = "sha256-bR5urq8sLBqH6NekQmk3qCAGHl8IrSdv1NaFX1bkizk=";

  meta = {
    description = "Command line tool to show clear git graphs arranged for your branching model";
    homepage = "https://github.com/git-bahn/git-graph";
    license = lib.licenses.mit;
    mainProgram = "git-graph";
    platforms = lib.platforms.unix;
  };
})
