{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
}:

buildGoModule (finalAttrs: {
  pname = "helm-ls";
  version = "0.5.5";

  src = fetchFromGitHub {
    owner = "mrjosh";
    repo = "helm-ls";
    tag = "v${finalAttrs.version}";
    hash = "sha256-XHXar1xLKqeYJ5rGBENmydLu58qkH7GXOvrUujn6TMo=";
  };

  vendorHash = "sha256-wLHnY/vX4ARd3Tx03f/GNCnILrmMNOEUK8o4GItfTJM=";

  nativeBuildInputs = [ installShellFiles ];

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${finalAttrs.version}"
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    mv $out/bin/helm-ls $out/bin/helm_ls
    installShellCompletion --cmd helm_ls \
      --bash <($out/bin/helm_ls completion bash) \
      --fish <($out/bin/helm_ls completion fish) \
      --zsh <($out/bin/helm_ls completion zsh)
  '';

  meta = {
    description = "Language server for Helm";
    changelog = "https://github.com/mrjosh/helm-ls/releases/tag/v${finalAttrs.version}";
    homepage = "https://github.com/mrjosh/helm-ls";
    license = lib.licenses.mit;
    mainProgram = "helm_ls";
    platforms = lib.platforms.unix;
  };
})
