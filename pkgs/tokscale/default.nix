{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  openssl,
  procps,
  testers,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tokscale";
  version = "4.25.0";

  src = fetchFromGitHub {
    owner = "junhoyeo";
    repo = "tokscale";
    tag = "v${finalAttrs.version}";
    hash = "sha256-QjK1xE8wjJ93l0yHdpHqWDRvmEmGnwljaVDxffvh9eU=";
  };

  cargoHash = "sha256-uVq//0gjUhZ7y8cNi4H+gtIdOpBen57P+Y+ffW0kBu0=";

  env.OPENSSL_NO_VENDOR = "1";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ openssl ];

  # A report test checks with the `kill` program that a timed-out child is gone
  nativeCheckInputs = [ procps ];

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
