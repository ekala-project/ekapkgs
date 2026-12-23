{
  stdenv,
  lib,
  fetchFromGitHub,
  buildGoModule,
  installShellFiles,
}:

buildGoModule (finalAttrs: {
  pname = "kubelogin";
  version = "0.2.23";

  src = fetchFromGitHub {
    owner = "Azure";
    repo = "kubelogin";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-G3GNadOMRVlYjo4OKBuKuEkeqOsRBCyzW5wg0EdBzpg=";
  };

  vendorHash = "sha256-VKbreMONHPFuWsbo7s7nqyY83jh3yOwtCbZGc88UD60=";

  subPackages = [ "." ];

  ldflags = [
    "-X main.gitTag=v${finalAttrs.version}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    $out/bin/kubelogin completion bash >kubelogin.bash
    $out/bin/kubelogin completion fish >kubelogin.fish
    $out/bin/kubelogin completion zsh >kubelogin.zsh
    installShellCompletion kubelogin.{bash,fish,zsh}
  '';

  meta = {
    description = "Kubernetes credential plugin implementing Azure authentication";
    mainProgram = "kubelogin";
    inherit (finalAttrs.src.meta) homepage;
    license = lib.licenses.mit;
  };
})
