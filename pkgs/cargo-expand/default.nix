{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-expand";
  version = "1.0.129";

  src = fetchFromGitHub {
    owner = "dtolnay";
    repo = "cargo-expand";
    tag = finalAttrs.version;
    hash = "sha256-zbafhZYAx41Sr5tGnbsNlMG2sI9xYXgZoQoC+sqf4KE=";
  };

  cargoHash = "sha256-SOmmhL2aEpwXh+Sn1M/YfPR7bLpnjC/8m3Jv+tMrU+A=";

  doInstallCheck = true;

  meta = {
    description = "Cargo subcommand to show result of macro expansion";
    homepage = "https://github.com/dtolnay/cargo-expand";
    changelog = "https://github.com/dtolnay/cargo-expand/releases/tag/${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "cargo-expand";
    platforms = lib.platforms.unix;
  };
})
