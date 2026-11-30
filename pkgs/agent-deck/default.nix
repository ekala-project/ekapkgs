{
  lib,
  buildGoModule,
  fetchFromGitHub,
  testers,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

buildGoModule (finalAttrs: {
  pname = "agent-deck";
  version = "1.16.42";

  src = fetchFromGitHub {
    owner = "asheshgoplani";
    repo = "agent-deck";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PIdLmf8ZfhbEWxW09AjSvviynpJ4zOIkLk4RyF9mmQo=";
  };

  vendorHash = "sha256-Y8/un4ndDtfy95AQrZnANVTzrI03pmAlemCv2iEVoV0=";

  subPackages = [ "cmd/agent-deck" ];

  ldflags = [
    "-s"
    "-w"
    "-X=main.Version=${finalAttrs.version}"
  ];

  # Upstream's suite launches the full TUI and is timing/network sensitive.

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
    description = "AI agent command center";
    homepage = "https://github.com/asheshgoplani/agent-deck";
    changelog = "https://github.com/asheshgoplani/agent-deck/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "agent-deck";
    platforms = lib.platforms.unix;
  };
})
