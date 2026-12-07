{
  lib,
  buildGoModule,
  fetchFromGitHub,
  makeWrapper,
  installShellFiles,
  buildkit ? null,
  cni-plugins ? null,
  extraPackages ? [ ],
}:

buildGoModule (finalAttrs: {
  pname = "nerdctl";
  version = "2.4.3";

  src = fetchFromGitHub {
    owner = "containerd";
    repo = "nerdctl";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6u1sBPBSrPTxuFxga2rrtXXF01RgRxL+wBBDhkxuKmA=";
  };

  vendorHash = "sha256-qFZ7r8vnl0DTTlUj8LcD5ulRGSd4nE0vjjqimoX09m4=";

  nativeBuildInputs = [
    makeWrapper
    installShellFiles
  ];

  ldflags =
    let
      t = "github.com/containerd/nerdctl/v${lib.versions.major finalAttrs.version}/pkg/version";
    in
    [
      "-s"
      "-w"
      "-X ${t}.Version=v${finalAttrs.version}"
      "-X ${t}.Revision=<unknown>"
    ];

  excludedPackages = [ "mod/tigron" ];

  # Only run the unit tests (upstream's `make test-unit`): the tests under
  # cmd/nerdctl are integration tests that run the nerdctl binary against a
  # running (rootless) containerd, which the sandbox doesn't have
  preCheck = ''
    getGoDirs() {
      go list ./pkg/...
    }
  '';

  checkFlags =
    let
      skippedTests = [
        # stat host paths (/mnt/foo, /test/volume) missing in the sandbox
        "TestProcessFlagV"
        "TestProcessFlagMountVolumeNoCopy"
        # allocate host ports, which the sandbox's network namespace doesn't allow
        "TestParseFlagP"
        "TestParseFlagPHostRangePool"
        # compares against /run/systemd/resolve/resolv.conf of the host
        "TestGet"
      ];
    in
    [ "-skip=^(${builtins.concatStringsSep "|" skippedTests})$" ];

  postInstall =
    let
      runtimePath = lib.makeBinPath (lib.optional (buildkit != null) buildkit ++ extraPackages);
      cniPath = lib.optionalString (cni-plugins != null) "${cni-plugins}/bin";
    in
    ''
      wrapProgram $out/bin/nerdctl \
        ${lib.optionalString (runtimePath != "") "--prefix PATH : \"${runtimePath}\""} \
        ${lib.optionalString (cniPath != "") "--prefix CNI_PATH : \"${cniPath}\""}

      export HOME=$(mktemp -d)
      installShellCompletion --cmd nerdctl \
        --bash <($out/bin/nerdctl completion bash) \
        --fish <($out/bin/nerdctl completion fish) \
        --zsh <($out/bin/nerdctl completion zsh)
    '';

  meta = {
    homepage = "https://github.com/containerd/nerdctl/";
    changelog = "https://github.com/containerd/nerdctl/releases/tag/v${finalAttrs.version}";
    description = "Docker-compatible CLI for containerd";
    mainProgram = "nerdctl";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
})
