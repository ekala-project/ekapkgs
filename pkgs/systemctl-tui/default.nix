{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "systemctl-tui";
  version = "0.9.2";

  src = fetchFromGitHub {
    owner = "rgwood";
    repo = "systemctl-tui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Xo7AMuKEq9ytwX8+taJ7ciwNK2MYI2ypNQCpnGpOJ9w=";
  };

  cargoHash = "sha256-1TYTXa04ePiuv5yTJXTy1SlVDWuuoh46tCRncBzfIz4=";

  nativeInstallCheckInputs = [
  ];

  doInstallCheck = true;

  meta = {
    description = "Simple TUI for interacting with systemd services and their logs";
    homepage = "https://crates.io/crates/systemctl-tui";
    changelog = "https://github.com/rgwood/systemctl-tui/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "systemctl-tui";
  };
})
