{
  lib,
  rustPlatform,
  fetchFromGitHub,
  gitMinimal,
  pkg-config,
  sqlite,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "gmap";
  version = "0.6.1";

  src = fetchFromGitHub {
    owner = "seeyebe";
    repo = "gmap";
    tag = "v${finalAttrs.version}";
    hash = "sha256-C9n8ohlL+MWYPiVe4rca7MKumSu19zuPKQ47Dke2hzk=";
  };

  cargoHash = "sha256-sFzXG2UO+eLAZkDTwsv635+P9QdBMMF7yEELyiYdyTc=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ sqlite ];

  # tests/cli.rs builds throwaway repositories with the git CLI
  nativeCheckInputs = [ gitMinimal ];

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Command-line tool for visualizing Git activity";
    longDescription = ''
      gmap helps you understand your Git repository at a glance — not
      just what changed, but when, how much, and by whom. Visualize
      commit activity over time, spot churn-heavy files, explore
      contributor dynamics, and more — all from your terminal.

      Built for developers who live in the CLI and want quick,
      powerful insights.
    '';
    homepage = "https://github.com/seeyebe/gmap";
    changelog = "https://github.com/seeyebe/gmap/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    mainProgram = "gmap";
    platforms = lib.platforms.unix;
  };
})
