{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "treemd";
  version = "0.16.0";

  src = fetchFromGitHub {
    owner = "Epistates";
    repo = "treemd";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tXa4+N5qynYqdrZ8kfODgy80Ku8v+9bg0DJcfIkGJY4=";
  };

  cargoHash = "sha256-3VBfBY3VLjZhRLcjsXqMxD5SivQnn9xKXi4DIuyP5Bs=";

  doInstallCheck = true;

  meta = {
    description = "TUI/CLI markdown navigator with tree-based structural navigation";
    homepage = "https://github.com/Epistates/treemd";
    changelog = "https://github.com/Epistates/treemd/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "treemd";
  };
})
