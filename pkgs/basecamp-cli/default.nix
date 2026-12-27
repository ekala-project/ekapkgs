{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  makeWrapper,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "basecamp-cli";
  version = "0.35.0";

  src = fetchFromGitHub {
    owner = "basecamp";
    repo = "basecamp-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tzkfik0uFIJmIIOAMA43Pxo1ODwpSEgZk7LqHQ1HVGY=";
  };

  vendorHash = "sha256-9bN/PxCIBLmOMAYi/dOnK39qaIa/g69SPw+7pqzm6RM=";

  env.CGO_ENABLED = 0;

  subPackages = [ "cmd/basecamp" ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/basecamp/basecamp-cli/internal/version.Version=${finalAttrs.version}"
  ];

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
  ];

  doCheck = true;

  checkPhase = ''
    runHook preCheck
    go test -p "$NIX_BUILD_CORES" ./internal/{completion,output,urlarg,version}
    runHook postCheck
  '';

  postInstall = ''
    wrapProgram "$out/bin/basecamp" --set-default BASECAMP_NO_UPDATE_CHECK 1
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd basecamp \
      --bash <($out/bin/basecamp completion bash) \
      --fish <($out/bin/basecamp completion fish) \
      --zsh <($out/bin/basecamp completion zsh)
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  versionCheckProgramArg = "--version";

  meta = {
    description = "CLI for Basecamp project management";
    homepage = "https://github.com/basecamp/basecamp-cli";
    changelog = "https://github.com/basecamp/basecamp-cli/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    mainProgram = "basecamp";
  };
})
