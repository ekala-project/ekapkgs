{
  git,
  lib,
  runtimeShell,
  buildGoModule,
  fetchFromGitHub,
  testers,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "beads-viewer";
  version = "0.30.0";

  src = fetchFromGitHub {
    owner = "Dicklesworthstone";
    repo = "beads_viewer";
    tag = "v${finalAttrs.version}";
    hash = "sha256-WY3SMAkQv4WafyfGV5f8whMrY5DPSq3eGY6SBulu6c8=";
  };

  vendorHash = null;

  # Drop the toolchain directive that pins a newer Go than the package set.
  postPatch = ''
    sed -i '/^toolchain /d' go.mod
  '';

  subPackages = [ "cmd/bv" ];

  ldflags = [
    "-s"
    "-w"
    # Upstream resolves the exported Version in init() from the unexported
    # `version` variable, so inject there.
    "-X github.com/Dicklesworthstone/beads_viewer/pkg/version.version=v${finalAttrs.version}"
  ];

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    version = "v${finalAttrs.version}";
  };

  # tests run git
  nativeCheckInputs = [ git ];

  checkFlags = [
    # Time bomb: its fixture issues were last updated on 2026-11-25, so
    # `--check-drift` reports them as stale (exit 2) 14 days later
    "-skip=^TestWave36_GlobalGraphRootAndPagesHistoryTimeout$"
  ];

  preCheck = ''
    # bv takes "now" from SOURCE_DATE_EPOCH (1980 in the sandbox), which breaks
    # the tests comparing against the current time
    unset SOURCE_DATE_EPOCH
    # fake cass/br executables written by the tests use /usr/bin/env
    substituteInPlace cmd/bv/main_test.go \
      --replace-fail 'Sprintf(`#!/usr/bin/env bash' 'Sprintf(`#!${runtimeShell}' \
      --replace-fail '[]byte("#!/usr/bin/env bash' '[]byte("#!${runtimeShell}'
  '';

  meta = {
    description = "Graph-aware TUI for the Beads issue tracker";
    homepage = "https://github.com/Dicklesworthstone/beads_viewer";
    changelog = "https://github.com/Dicklesworthstone/beads_viewer/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "bv";
    platforms = lib.platforms.unix;
  };
})
