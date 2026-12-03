{
  lib,
  fetchFromGitHub,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mprocs";
  version = "0.11.0";

  src = fetchFromGitHub {
    owner = "pvolok";
    repo = "dekit";
    tag = "v${finalAttrs.version}";
    hash = "sha256-QFC0yarqanw9+8uphxOEDM0+XNtZufUUxQPkWGO3Lyw=";
  };

  cargoHash = "sha256-DaqS4fdLL4KkbKtVk0WYR8hvaznf4BJp+R43euSqyEk=";

  meta = {
    description = "TUI tool to run multiple commands in parallel and show the output of each command separately";
    homepage = "https://github.com/pvolok/dekit";
    changelog = "https://github.com/pvolok/dekit/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    mainProgram = "mprocs";
  };
})
