{
  lib,
  buildGoModule,
  fetchFromGitHub,
  testers,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "sidecar";
  version = "1.19.0";

  src = fetchFromGitHub {
    owner = "marcus";
    repo = "sidecar";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qPX5IdHMYlz9klXx4TY3t+kUJJgUlu2Cngam02z61zs=";
  };

  vendorHash = "sha256-9lFpx8BxS01OLbIC0BGj5LpPZc/9yxM3W4aDcngxvWs=";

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
