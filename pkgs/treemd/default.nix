{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "treemd";
  version = "0.13.0";

  src = fetchFromGitHub {
    owner = "Epistates";
    repo = "treemd";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Bc2iVy961/2J0mQAwAeknDmTsgYR5S96P0a+bESi0OE=";
  };

  cargoHash = "sha256-39tIVhbQXciZPMpJ9R5HQwAiAU7tjDc7Wrddm+5QlYs=";

  doInstallCheck = true;

  meta = {
    description = "TUI/CLI markdown navigator with tree-based structural navigation";
    homepage = "https://github.com/Epistates/treemd";
    changelog = "https://github.com/Epistates/treemd/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "treemd";
  };
})
