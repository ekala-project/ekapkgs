{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  openssl,
  procps,
  coreutils,
  testers,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tokscale";
  version = "4.30.0";

  src = fetchFromGitHub {
    owner = "junhoyeo";
    repo = "tokscale";
    tag = "v${finalAttrs.version}";
    hash = "sha256-RWYeM7hle1lYoUkd+54nhVuUFdeDieLa6N/mRX61QJQ=";
  };

  cargoHash = "sha256-sWSGvaGMjVP0ENGc9IZXW8IiLUA8kvO0Rq5PxJQEqxU=";

  env.OPENSSL_NO_VENDOR = "1";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ openssl ];

  # A report test checks with the `kill` program that a timed-out child is gone
  nativeCheckInputs = [ procps ];

  # Tests run `sleep` and `cat` from /bin, either explicitly (the fake `amp`
  # script) or through the default search path of a cleared environment (the
  # antigravity CSRF sleeper); the sandbox has neither
  postPatch = ''
    substituteInPlace crates/tokscale-cli/src/antigravity.rs \
      --replace-fail 'Command::new("sleep")' 'Command::new("${lib.getExe' coreutils "sleep"}")'
    substituteInPlace crates/tokscale-cli/tests/amp_sync.rs \
      --replace-fail /bin/sleep ${lib.getExe' coreutils "sleep"} \
      --replace-fail /bin/cat ${lib.getExe' coreutils "cat"}
  '';

  # The autosubmit systemd spec tests create the config and log directories
  # under $HOME
  preCheck = ''
    export HOME=$(mktemp -d)
  '';

  # Tests share process-wide state without isolation: antigravity tests narrow
  # PATH to /usr/bin:/bin (so concurrent tests cannot find `kill`), and tests
  # using the current time purge the in-memory cooldowns the claude cooldown
  # tests assert on
  dontUseCargoParallelTests = true;

  # These set TZ to a zone name, which chrono only resolves from
  # /usr/share/zoneinfo and similar FHS paths missing in the sandbox
  checkFlags = map (t: "--skip=${t}") [
    "test_auto_pinning_never_overwrites_a_settings_file_it_could_not_read"
    "test_auto_pinning_recovers_from_a_bucket_timezone_that_names_no_zone"
    "test_first_run_pins_the_host_timezone_without_changing_its_own_output"
    "test_graph_single_day_filter_uses_local_timezone_boundaries"
    "test_submit_dry_run_preserves_local_date_ahead_of_utc"
    "test_unpinned_first_scan_still_buckets_by_the_host_timezone"
  ];

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    version = finalAttrs.version;
  };

  meta = {
    description = "CLI and TUI for AI token usage analytics";
    homepage = "https://github.com/junhoyeo/tokscale";
    changelog = "https://github.com/junhoyeo/tokscale/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "tokscale";
    platforms = lib.platforms.unix;
  };
})
