{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "viu";
  version = "1.8.0";

  src = fetchFromGitHub {
    owner = "atanunq";
    repo = "viu";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PYVOOsoK1SVHK1Ek3FZwmcjvzWTxGijI/SkYd6rC6N4=";
  };

  cargoHash = "sha256-ATTJxoly4/dbJCexPRa5hfkZ9pqNMRQxa13oKNB0RWQ=";

  meta = {
    description = "Command-line application to view images from the terminal written in Rust";
    homepage = "https://github.com/atanunq/viu";
    license = lib.licenses.mit;
    mainProgram = "viu";
  };
})
