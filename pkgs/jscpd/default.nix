{
  lib,
  rustPlatform,
  fetchFromGitHub,
  testers,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "jscpd";
  version = "5.4.4";

  src = fetchFromGitHub {
    owner = "kucherenko";
    repo = "jscpd";
    tag = "v${finalAttrs.version}";
    hash = "sha256-YPrgBatHZ1DZMl3NKKdhAHOEe3rIkQJGVtoYk1kIasU=";
  };

  sourceRoot = "${finalAttrs.src.name}/rust";

  cargoHash = "sha256-JAB+WnuiYDyj9ZJwmZQHWNSqvV+FDEqJ+SgMbfzmNE8=";

  cargoBuildFlags = [
    "-p"
    "jscpd"
  ];

  # Workspace tests exercise fixtures outside the rust/ source root.

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    version = finalAttrs.version;
  };

  meta = {
    description = "Copy/paste detector for programming source code";
    homepage = "https://jscpd.dev";
    changelog = "https://github.com/kucherenko/jscpd/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "jscpd";
    platforms = lib.platforms.all;
  };
})
