{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "symfony-cli";
  version = "5.23.0";

  src = fetchFromGitHub {
    owner = "symfony-cli";
    repo = "symfony-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-oH5LBoPVnL1EcyxM8nJMu8wntfXXWGAzHEcQb8kTUNk=";
  };

  vendorHash = "sha256-YFcv+lmD8TZUsN2zYK1usfuLVqzGYdsJ+ScDRcpSORs=";

  ldflags = [
    "-s"
    "-w"
    "-X main.channel=stable"
    "-X main.version=${finalAttrs.version}"
  ];

  postInstall = ''
    mv $out/bin/symfony-cli $out/bin/symfony
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  versionCheckProgramArg = "version";

  meta = {
    description = "Developer tool to build, run, and manage Symfony applications";
    homepage = "https://symfony.com/download";
    changelog = "https://github.com/symfony-cli/symfony-cli/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.agpl3Only;
    mainProgram = "symfony";
  };
})
