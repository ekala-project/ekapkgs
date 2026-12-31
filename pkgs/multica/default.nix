{
  lib,
  buildGoModule,
  fetchFromGitHub,
  gitMinimal,
  procps,
  testers,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "multica";
  version = "0.19.2";

  src = fetchFromGitHub {
    owner = "multica-ai";
    repo = "multica";
    tag = "v${finalAttrs.version}";
    hash = "sha256-WCc9246YKWex2Poraz5/WENIgYcLkB1bTn5NEDarSfc=";
  };

  sourceRoot = "${finalAttrs.src.name}/server";

  subPackages = [ "cmd/multica" ];

  vendorHash = "sha256-aVfJq9P4a/RB9dYwT9Wrtc9I1lcDWy+FzjDoa+q7OPg=";

  ldflags = [ "-X main.version=${finalAttrs.version}" ];

  # The daemon stop tests inspect processes with `ps` and spawn `/bin/sleep`,
  # which does not exist in the sandbox. The gh proxy tests run `git`.
  nativeCheckInputs = [
    gitMinimal
    procps
  ];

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
