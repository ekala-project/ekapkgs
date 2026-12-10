{
  lib,
  buildGoModule,
  fetchFromGitHub,
  procps,
  testers,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "multica";
  version = "0.14.3";

  src = fetchFromGitHub {
    owner = "multica-ai";
    repo = "multica";
    tag = "v${finalAttrs.version}";
    hash = "sha256-SfwKd/2+In/OqovtAgWBEI0zqj1k+TthAgVAgvHgEpU=";
  };

  sourceRoot = "${finalAttrs.src.name}/server";

  subPackages = [ "cmd/multica" ];

  vendorHash = "sha256-W3bHgeD4Q1p5X7XZmOAq4FyrtJF3684EmJV9ZaFnZxE=";

  ldflags = [ "-X main.version=${finalAttrs.version}" ];

  # The daemon stop tests inspect processes with `ps` and spawn `/bin/sleep`,
  # which does not exist in the sandbox.
  nativeCheckInputs = [ procps ];

  postPatch = ''
    substituteInPlace cmd/multica/cmd_daemon_stop_completion_unix_test.go \
      --replace-fail '"/bin/sleep"' '"sleep"'
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    version = finalAttrs.version;
  };

  meta = {
    description = "Command-line interface for the Multica platform";
    homepage = "https://github.com/multica-ai/multica";
    changelog = "https://github.com/multica-ai/multica/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.unfree;
    mainProgram = "multica";
    platforms = lib.platforms.unix;
  };
})
