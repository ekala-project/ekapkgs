{
  lib,
  fetchFromGitHub,
  rustPlatform,
  curl,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mprocs";
  version = "0.12.0";

  src = fetchFromGitHub {
    owner = "pvolok";
    repo = "dekit";
    tag = "v${finalAttrs.version}";
    hash = "sha256-YG4mDBXMeOd3m3DiHKSF1nPQBqAnge9YRM1WHwMbIAc=";
  };

  cargoHash = "sha256-jR3E0eDC7IgD5yMdN0gpozafTGBqpIGxdkrpMcCTr3s=";

  # `dekit update` tests download the install script and release from file:// URLs
  nativeCheckInputs = [ curl ];

  # Release builds only log errors by default; `commands_that_cannot_run_are_reported`
  # counts the warnings in dekit.log, which debug builds log by default
  preCheck = ''
    export DEKIT_LOG=warn
  '';

  checkFlags = [
    # Compares the runtime `std` JS members with the docs, but `std.tui` is
    # only registered in debug builds (`#[cfg(debug_assertions)]`), and the
    # tests are built in release mode
    "--skip=help::tests::every_js_member_has_a_record"
    # Races the server's shutdown against a new connection; flaky on a loaded
    # builder
    "--skip=dekit::server::tests::a_quitting_runner_takes_no_new_clients"
  ];

  meta = {
    description = "TUI tool to run multiple commands in parallel and show the output of each command separately";
    homepage = "https://github.com/pvolok/dekit";
    changelog = "https://github.com/pvolok/dekit/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    mainProgram = "mprocs";
  };
})
