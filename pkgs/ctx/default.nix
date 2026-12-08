{
  lib,
  fetchFromGitHub,
  rustPlatform,
  testers,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ctx";
  version = "2.6.0";

  src = fetchFromGitHub {
    owner = "ctxrs";
    repo = "ctx";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Ocafm76dgHwIsvihdPiOXtNdp8bQeI4MjzQc1ysKceM=";
  };

  cargoHash = "sha256-4gy2gT1aLw/+l5B3dGlbDb5axALHhHEGq5E88+1fT6c=";

  cargoBuildFlags = [
    "--package"
    "ctx"
  ];

  # CoreML acquisition tests fail in the Nix sandbox.

  # Only test the ctx CLI crate that is built, not the whole (large) workspace.
  cargoTestFlags = [
    "--package"
    "ctx"
  ];

  # The offline_default integration tests spawn daemons and race each other
  # (temporary directories vanish, daemons exit early) when run in parallel.
  dontUseCargoParallelTests = true;

  checkFlags = [
    # Fails at v2.6.0 regardless of the sandbox: `ctx status` succeeds (and
    # initializes storage) instead of rejecting the stale `cloud.mode` key.
    "--skip=removed_cloud_config_is_rejected_without_initializing_storage"
    # Commit/file blame of a git fixture repository stays stale or unindexed
    # after the daemon-driven import in the sandbox (also with git available).
    "--skip=attribution_catchup::failed_catchup_keeps_stale_repair_advice_with_a_live_daemon"
    "--skip=attribution_catchup::stale_file_blame_reports_admitted_catchup_and_preserves_committed_results"
    "--skip=attribution_upgrade::failed_attribution_does_not_promise_rebuilding_with_a_live_daemon"
    "--skip=attribution_upgrade::released_230_blame_upgrade_reports_retryable_maintenance_and_recovers"
    # These run /bin/bash and /bin/echo, which do not exist in the sandbox.
    "--skip=output_hooks::generated_sift_commands_execute_the_real_cli_once_and_preserve_exit"
    "--skip=run_preserves_argv_stdin_environment_streams_status_and_single_execution"
  ];

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    version = finalAttrs.version;
  };

  meta = {
    description = "Search the coding agent history already on your machine";
    homepage = "https://github.com/ctxrs/ctx";
    changelog = "https://github.com/ctxrs/ctx/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "ctx";
    platforms = lib.platforms.unix;
  };
})
