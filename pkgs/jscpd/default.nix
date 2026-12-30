{
  lib,
  rustPlatform,
  fetchFromGitHub,
  git,
  testers,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "jscpd";
  version = "5.5.0";

  src = fetchFromGitHub {
    owner = "kucherenko";
    repo = "jscpd";
    tag = "v${finalAttrs.version}";
    hash = "sha256-iPnmdc6nPGvJ3s1YmyNwizSNrb7N39dphhxQ0Y216Go=";
  };

  sourceRoot = "${finalAttrs.src.name}/rust";

  cargoHash = "sha256-tkZKsBMg40JCIhlQGf+dV31MNrMeEan07LkydD2nwB8=";

  cargoBuildFlags = [
    "-p"
    "jscpd"
  ];

  # Workspace tests exercise fixtures outside the rust/ source root.

  # blame/walker tests shell out to git.
  nativeCheckInputs = [ git ];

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
