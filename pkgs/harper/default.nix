{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "harper";
  version = "3.5.0";

  src = fetchFromGitHub {
    owner = "Automattic";
    repo = "harper";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ECvpyu/be4GYzWPd3FHvBuY5EQYZST+jilUMX0Oj5b8=";
  };

  cargoHash = "sha256-1KmwlAf0kAaN/wFYZw+bnBhysxBX7SwR1O4b92S7CtA=";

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
  };
})
