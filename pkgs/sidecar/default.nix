{
  lib,
  buildGoModule,
  fetchFromGitHub,
  testers,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "sidecar";
  version = "1.18.0";

  src = fetchFromGitHub {
    owner = "marcus";
    repo = "sidecar";
    tag = "v${finalAttrs.version}";
    hash = "sha256-w7cyj9gpIpTtYAyisEo+LtYM8YSoP5ktJ7bcC/QDNaE=";
  };

  vendorHash = "sha256-v0RmWWYKO/baIltn/Is5/PWyX3Lbn7FKz8pFFGfCrpw=";

  subPackages = [ "cmd/sidecar" ];

  ldflags = [
    "-s"
    "-w"
    "-X=main.Version=${finalAttrs.version}"
  ];

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    version = finalAttrs.version;
  };

  meta = {
    description = "Terminal-based development companion for AI coding agents";
    homepage = "https://github.com/marcus/sidecar";
    changelog = "https://github.com/marcus/sidecar/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "sidecar";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
