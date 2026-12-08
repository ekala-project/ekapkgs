{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
}:

buildGoModule (finalAttrs: {
  pname = "velero";
  version = "1.19.0";

  src = fetchFromGitHub {
    owner = "vmware-tanzu";
    repo = "velero";
    tag = "v${finalAttrs.version}";
    hash = "sha256-K0maG1STL61ceVRGKTgpDOYNe2s8Ct2dWTk1CobZooo=";
  };

  ldflags = [
    "-s"
    "-w"
    "-X github.com/vmware-tanzu/velero/pkg/buildinfo.Version=v${finalAttrs.version}"
    "-X github.com/vmware-tanzu/velero/pkg/buildinfo.ImageRegistry=velero"
    "-X github.com/vmware-tanzu/velero/pkg/buildinfo.GitTreeState=clean"
    "-X github.com/vmware-tanzu/velero/pkg/buildinfo.GitSHA=none"
  ];

  vendorHash = "sha256-FhHYRbsOc4icID/JDXliVK+Df3dpdClA0YfcrGZK7oE=";

  excludedPackages = [
    "issue-template-gen"
    "release-tools"
    # End-to-end and performance tests against a live Kubernetes cluster.
    "test/e2e"
    "test/perf"
    "v1"
    "velero-restic-restore-helper"
  ];

  checkFlags =
    let
      skippedTests = [
        # The controller suite starts a kube-apiserver and etcd via envtest
        # (/usr/local/kubebuilder/bin), which the sandbox does not have.
        "TestAPIs"
        # pkg/uploader/kopia's snapshots the host's /var (this also skips
        # pkg/uploader/block's test of the same name).
        "TestSnapshotSource"
        # Its canceled_in_progress case races the cancellation against the
        # mocked writes and fails on a loaded builder. (go test -skip cannot
        # name a subtest here without also requiring one of the other tests.)
        "TestBlockUploaderBackup"
      ];
    in
    [ "-skip=^(${lib.concatStringsSep "|" skippedTests})$" ];

  installCheckPhase = ''
    $out/bin/velero version --client-only | grep ${finalAttrs.version} > /dev/null
  '';

  nativeBuildInputs = [ installShellFiles ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    $out/bin/velero completion bash > velero.bash
    $out/bin/velero completion zsh > velero.zsh
    installShellCompletion velero.{bash,zsh}
  '';

  meta = {
    description = "Utility for managing disaster recovery, specifically for your Kubernetes cluster resources and persistent volumes";
    homepage = "https://velero.io/";
    changelog = "https://github.com/vmware-tanzu/velero/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
  };
})
