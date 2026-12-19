{
  lib,
  stdenv,
  fetchFromGitHub,
  installShellFiles,
  openssl,
  pkg-config,
  rustPlatform,
  bashInteractive,
  python3,
  git,
  ncurses,
  procps,
  tzdata,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "atuin";
  version = "18.26.0";

  src = fetchFromGitHub {
    owner = "atuinsh";
    repo = "atuin";
    tag = "v${finalAttrs.version}";
    hash = "sha256-M7/+0jVkwD/ojZu84YaktMqvutkN3Xc3BAv6bnDjfQY=";
  };

  cargoHash = "sha256-VmfU/3mK9uJNr/Gq16YTcw5RHRfWWDnbQvyfyLPbHA8=";

  # atuin's default features include 'check-updates', which do not make sense
  # for distribution builds. List all other default features.
  buildNoDefaultFeatures = true;

  buildFeatures = [
    "client"
    "sync"
    "clipboard"
    "daemon"
  ];

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [ openssl ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd atuin \
      --bash <($out/bin/atuin gen-completions -s bash) \
      --fish <($out/bin/atuin gen-completions -s fish) \
      --zsh <($out/bin/atuin gen-completions -s zsh)
  '';

  # The unit tests of `atuin setup` assume the `ai` feature (they use its
  # types without a cfg gate), so test with it on top of the shipped features.
  checkFeatures = [
    "client"
    "sync"
    "clipboard"
    "daemon"
    "ai"
  ];

  checkFlags = [
    # These run `atuin pty-proxy`, which needs the pty-proxy feature we don't
    # build (upstream gates e2e_pty_proxy_init on it, but not these).
    "--skip=the_proxy_follows_its_shell_between_directories"
    "--skip=the_proxy_titles_the_terminal_after_the_program_in_the_foreground"
    "--skip=the_shell_starts_in_a_cwd_that_the_user_cant_reach_by_path"
    "--skip=the_shell_starts_at_home_from_a_cwd_that_the_user_cant_search"
    "--skip=a_shell_without_a_terminal_runs_outside_the_proxy"
    # Flaky: they write a shim script and exec it at once while other tests
    # fork; the shim sometimes never runs (seen failing in turn on separate runs).
    "--skip=atuin_exe::tests::a_new_version_calculates_for_itself"
    "--skip=atuin_exe::tests::a_shim_that_hangs_is_killed_with_its_children"
    # These need a running Postgres server.
    "--skip=postgres_authenticates_with_the_password_file"
    "--skip=registration"
    "--skip=change_password"
    "--skip=deleting_an_account_needs_its_password"
    "--skip=operator_creates_resets_and_deletes_a_user"
    "--skip=multi_user_test"
  ];

  nativeCheckInputs = [
    # The PTY tests run `clear` and create git repositories.
    git
    ncurses
    # atuin-common's probe tests check on killed children with `ps`.
    procps
    # The stand-in for the Hermes agent in the AI session tests is a Python script.
    python3
  ];

  preCheck = ''
    # The dotfiles tests write to the cache directory under $HOME.
    export HOME=$(mktemp -d)
    # The stats tests name IANA time zones.
    export TZDIR=${tzdata}/share/zoneinfo
    # The PTY tests drive bash's line editor, which stdenv's bash lacks.
    export ATUIN_E2E_BASH=${lib.getExe bashInteractive}
  '';

  meta = {
    description = "Replacement for a shell history which records additional commands context with optional encrypted synchronization between machines";
    homepage = "https://github.com/atuinsh/atuin";
    license = lib.licenses.mit;
    mainProgram = "atuin";
    platforms = lib.platforms.unix;
  };
})
