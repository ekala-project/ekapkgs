{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
}:

buildGoModule (finalAttrs: {
  pname = "timoni";
  version = "0.38.0";

  src = fetchFromGitHub {
    owner = "stefanprodan";
    repo = "timoni";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nuXrJGefURUuf8DHWpNsShhyY+P/kVv1HnvPLP7i1XU=";
  };

  vendorHash = "sha256-wwHhPEsF5ngIjI8qNBb8RJ/sHSbop+GhVKSaPWyXNMQ=";

  subPackages = [ "cmd/timoni" ];

  nativeBuildInputs = [ installShellFiles ];

  # Some tests require running Kubernetes instance

  ldflags = [
    "-s"
    "-X main.VERSION=${finalAttrs.version}"
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd timoni \
    --bash <($out/bin/timoni completion bash) \
    --fish <($out/bin/timoni completion fish) \
    --zsh <($out/bin/timoni completion zsh)
  '';

  nativeInstallCheckInputs = [
  ];

  doInstallCheck = true;

  meta = {
    homepage = "https://timoni.sh";
    changelog = "https://github.com/stefanprodan/timoni/releases/tag/v${finalAttrs.version}";
    description = "Package manager for Kubernetes, powered by CUE and inspired by Helm";
    mainProgram = "timoni";
    license = lib.licenses.asl20;
  };
})
