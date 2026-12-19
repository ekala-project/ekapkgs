{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  git,
  etcd,
  kubernetes,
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

  # The cmd/timoni tests run against an envtest control plane (etcd +
  # kube-apiserver on localhost); point envtest at the packaged binaries.
  # The sandbox has no default route, so kube-apiserver cannot pick an
  # advertise address on its own: wrap it to advertise loopback, which the
  # endpoint reconciler refuses, so turn that off.
  preCheck = ''
    export KUBEBUILDER_ASSETS=$TMPDIR/envtest-bin
    mkdir -p $KUBEBUILDER_ASSETS
    ln -s ${lib.getExe' etcd "etcd"} $KUBEBUILDER_ASSETS/etcd
    cat > $KUBEBUILDER_ASSETS/kube-apiserver <<EOF
    #!${stdenv.shell}
    exec ${lib.getExe' kubernetes "kube-apiserver"} --advertise-address=127.0.0.1 --endpoint-reconciler-type=none "\$@"
    EOF
    chmod +x $KUBEBUILDER_ASSETS/kube-apiserver
  '';

  # TestVendorCrd compares against golden files with `git diff --no-index`
  nativeCheckInputs = [ git ];

  checkFlags = [
    # Expect the source/revision annotations read from a git checkout of the
    # GitHub repository, which the fetched source is not
    "-skip=^Test_PushMod(_Archive)?$"
  ];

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
    platforms = lib.platforms.unix;
  };
})
