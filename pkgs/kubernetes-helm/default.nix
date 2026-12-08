# kubernetes-helm — Kubernetes package manager
{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  writableTmpDirAsHomeHook,
}:

buildGoModule (finalAttrs: {
  pname = "kubernetes-helm";
  version = "4.3.3";

  src = fetchFromGitHub {
    owner = "helm";
    repo = "helm";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8u4ljh+3Ue6Qggr+/bYjSs9nMLp/FSXK9T1LZjs4IHo=";
  };

  vendorHash = "sha256-CgdPLbO+yLfxB6T4tGwyqaNF9J1AdPybjHsvPYbVRfA=";

  subPackages = [ "cmd/helm" ];

  ldflags = [
    "-s"
    "-w"
    "-X helm.sh/helm/v4/internal/version.version=v${finalAttrs.version}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  # plugin tests create a wazero compilation cache under $HOME/.cache
  nativeCheckInputs = [ writableTmpDirAsHomeHook ];

  # test plugins are run through their `#!/usr/bin/env sh` shebangs
  preCheck = ''
    patchShebangs pkg/cmd/testdata
  '';

  postInstall = ''
    installShellCompletion --cmd helm \
      --bash <($out/bin/helm completion bash) \
      --fish <($out/bin/helm completion fish) \
      --zsh <($out/bin/helm completion zsh)
  '';

  meta = {
    description = "Kubernetes package manager";
    homepage = "https://helm.sh/";
    license = lib.licenses.asl20;
    mainProgram = "helm";
    platforms = lib.platforms.unix;
  };
})
