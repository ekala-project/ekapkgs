{
  lib,
  rustPlatform,
  fetchFromGitHub,
  cmake,
  pkg-config,
  testers,
  cacert,
  git,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "lean-ctx";
  version = "3.12.17";

  src = fetchFromGitHub {
    owner = "yvgude";
    repo = "lean-ctx";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qCrOUQGT3Wa7QHHlK4h39lU/xVmYEXrlFjfKTxd797k=";
  };

  cargoRoot = "rust";

  buildAndTestSubdir = "rust";

  cargoHash = "sha256-et4dx9EA8riScv20DsSFY++6fXTSPQeOfYi2GiC6tsM=";

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  # The recorder script of a codex test runs /usr/bin/env, which the sandbox
  # lacks; it gets a real PATH, so plain `env` works
  postPatch = ''
    substituteInPlace rust/crates/lean-ctx/src/cli/codex_protected_cmd_tests.rs \
      --replace-fail '/usr/bin/env > {dir}/env' 'env > {dir}/env'
  '';

  nativeCheckInputs = [
    git
    writableTmpDirAsHomeHook
  ];

  # reqwest clients in the relay tests need a CA bundle
  env.SSL_CERT_FILE = "${cacert}/etc/ssl/certs/ca-bundle.crt";

  # Test the lean-ctx package itself. The other workspace crates' suites
  # (engine, cloud, server, ext) assume a host system throughout: git run
  # with a cleared environment and PATH=/usr/bin:/bin, /usr/bin/false and
  # /bin/sleep, / owned by the user, process groups they can kill.
  cargoTestFlags = [
    "--package"
    "lean-ctx"
  ];

  checkFlags = [
    # Walks up from its temp dir checking ownership; the sandbox's / is owned by nobody
    "--skip=cli::workspace_cmd::tests::a_full_round_trip_through_the_commands"
    # Inspects other processes' identities, which the build sandbox hides
    "--skip=cli::dispatch::mcp_instances::tests::only_recorded_identity_proven_parented_servers_are_terminated"
    # Look bash up in a PATH of only /usr/bin and /bin, which the sandbox lacks
    "--skip=cli::shell_init::tests::posix_hook_aliases_work_after_snapshot_style_replay"
    "--skip=cli::shell_init::tests::posix_hook_intercepts_in_a_non_interactive_bash_env_shell"
    # Find the daemon they just started reported as a stale PID file: the
    # daemon's process identity check does not hold in the build sandbox
    "--skip=suite::serve_stop_scoped::"
    # Runs the hook with cwd /, whose contents differ in the sandbox (/build is
    # there); its `rm -rf build` case gets rewritten instead of passed through
    "--skip=suite::shell_and_agent_tests::hook_rewrite_gemini_gets_tool_input_without_a_decision"
    # Waits a fixed time for two instances to see each other's workers; flaky
    # on a loaded builder
    "--skip=suite::cloud_bus_cross_instance::leases_and_handoffs_cross_machines_through_cloud"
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
    description = "Context OS for AI development: compression, memory, and routing for LLM context";
    homepage = "https://github.com/yvgude/lean-ctx";
    changelog = "https://github.com/yvgude/lean-ctx/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "lean-ctx";
    platforms = lib.platforms.unix;
  };
})
