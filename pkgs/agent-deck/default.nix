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
  version = "1.16.44";

  src = fetchFromGitHub {
    owner = "asheshgoplani";
    repo = "agent-deck";
    tag = "v${finalAttrs.version}";
    hash = "sha256-AjXUn0Exwach4h5R4dNVQ58ceKfq2NGlvWcl2Acp4ME=";
  };

  vendorHash = "sha256-exlPJN2iSY5Ctn1pz4Z25wD4XYLQnpa2EGl0M3Q2st8=";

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
    # `agent-deck --version` prints "Agent Deck v<version>"; testVersion greps
    # for whole words, so the "v" prefix has to be part of the version string.
    version = "v${finalAttrs.version}";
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
