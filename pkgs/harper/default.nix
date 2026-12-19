{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "harper";
  version = "3.4.0";

  src = fetchFromGitHub {
    owner = "Automattic";
    repo = "harper";
    tag = "v${finalAttrs.version}";
    hash = "sha256-yO1WKsLbg9OjiOa3frv0LTJCDKeY34O/90UEHGjqmBI=";
  };

  cargoHash = "sha256-e2ARa0OzKnTiRfycAa/hoAjtJSL2Fbx+g9M7Sh5wQsc=";

  cargoBuildFlags = [
    "--package=harper-cli"
    "--package=harper-ls"
  ];

  cargoTestFlags = [
    "--package=harper-cli"
    "--package=harper-ls"
  ];

  meta = {
    description = "Grammar Checker for Developers";
    homepage = "https://github.com/Automattic/harper";
    changelog = "https://github.com/Automattic/harper/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "harper-ls";
    platforms = lib.platforms.unix;
  };
})
