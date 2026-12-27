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
  pname = "once";
  version = "0.3.4";

  src = fetchFromGitHub {
    owner = "basecamp";
    repo = "once";
    tag = "v${finalAttrs.version}";
    hash = "sha256-QJwNmMgtWC1sl2p3DY0mAGOuTKl7tVl/RpcYqepc1JA=";
  };

  vendorHash = "sha256-33oUetPogx70ZxHYoKS5/fs7wicPdx4M4IlCZ/8157I=";

  env.CGO_ENABLED = 0;

  subPackages = [ "cmd/once" ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/basecamp/once/internal/version.Version=v${finalAttrs.version}"
  ];

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
  ];

  doCheck = true;

  checkPhase = ''
    runHook preCheck
    go test -p "$NIX_BUILD_CORES" ./internal/{background,command,version}
    runHook postCheck
  '';

  postInstall = ''
    wrapProgram "$out/bin/once" --set ONCE_NO_SELF_UPDATE 1
  ''
  + lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd once \
      --bash <($out/bin/once completion bash) \
      --fish <($out/bin/once completion fish) \
      --zsh <($out/bin/once completion zsh)
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  versionCheckProgramArg = "version";

  meta = {
    description = "CLI and TUI for installing and managing self-hosted web applications";
    homepage = "https://github.com/basecamp/once";
    changelog = "https://github.com/basecamp/once/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    mainProgram = "once";
  };
})
