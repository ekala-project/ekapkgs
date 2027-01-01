{
  stdenv,
  lib,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  cmake,
  pkg-config,
  openssl,
  git,
  tzdata,
  util-linux,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mise";
  version = "2026.12.23";

  src = fetchFromGitHub {
    owner = "jdx";
    repo = "mise";
    tag = "v${finalAttrs.version}";
    hash = "sha256-OHN+TbfOkTe9ocnzwrB6pX92W9zRSDSgs3XhJvCb4JE=";
  };

  cargoHash = "sha256-TijY1Oo+U9ypP5RawHg1NEUhvGAVtBJaRC1qxEiJ2RY=";

  nativeBuildInputs = [
    cmake
    installShellFiles
    pkg-config
  ];

  buildInputs = [ openssl ];

  # disable warnings as errors for aws-lc-sys in checkPhase
  env.NIX_CFLAGS_COMPILE = "-Wno-error";

  nativeCheckInputs = [
    git
  ]
  # A nix_backend interrupt test detaches a grandchild with setsid.
  ++ lib.optional stdenv.hostPlatform.isLinux util-linux;

  # The tests share one fixture tree (upstream runs each in its own process
  # with nextest), so they race each other when run as threads.
  dontUseCargoParallelTests = true;

  # Only the unit tests: the two integration tests in tests/ run the built
  # binary with PATH=/usr/bin:/bin (task scripts calling sleep and grep) or a
  # HOME it cannot write; upstream's own Nix build skips the second too.
  cargoTestFlags = [
    "--lib"
    "--bins"
  ];

  checkFlags = map (t: "--skip=${t}") [
    # Copy the host's /usr/bin/sleep or /bin/sleep.
    "toolset::running::tests::"
    # Require every directory up to / to be owned by root or the build user
    # and not group/world writable, which the sandbox's /build is not.
    "plugins::system_plugins::tests::"
    "config::config_file::typed_consent::tests::ownership_checks_"
    # Same check for the Nix backend's store root, installation parents and
    # launcher directories: the sandbox's / belongs to the overflow uid.
    "backend::nix_backend::flake::run::tests::"
    "backend::nix_backend::install::tests::standalone_retirement_excludes_collection_until_the_prefix_is_gone"
    "backend::nix_backend::install::tests::an_installation_set_aside_gives_up_only_its_own_copy"
    "backend::nix_backend::flake::develop::shared::tests::packages_are_found_whatever_the_length_of_the_root"
    "backend::nix_backend::roots::"
    "packages::nix::tests::"
    "cli::flake_args::tests::build_hook_command_skips_excluded_wrapper_dir_after_hook"
    # Sets the setuid bit, which the sandbox forbids.
    "system_install::tests::archive_boundary"
    # Finds the vendored-sources registry cargoSetupHook writes to
    # /build/.cargo/config.toml.
    "backend::cargo::native_binstall::tests::cargo_registry_config_sends_the_install_to_cargo"
    # Run generated wrapper scripts through interpreters at host paths
    # (also skipped by upstream's own Nix build for spm).
    "backend::gem::tests::unix_wrapper_quotes_paths_with_shell_metacharacters"
    "backend::spm::tests::test_inline_install_command_uses_install_environment"
    # Run the generated jar launcher (#!/bin/sh, needs readlink) with
    # PATH=<stub dir>:/usr/bin:/bin.
    "backend::aqua::lock_candidate_tests::test_wrap_jar_bins_launcher_finds_its_jar_from_another_directory"
    "backend::aqua::lock_candidate_tests::test_wrap_jar_bins_launcher_resolves_nested_links_physically"
    # Runs its completers with PATH=<stub dir>:/usr/bin:/bin, so their `awk`
    # is missing.
    "cli::completion::shell_name_tests::a_run_completer_does_not_evaluate_the_words_it_is_given"
  ];

  preCheck = ''
    # Fixture plugins use #!/usr/bin/env bash.
    patchShebangs test/data
    # tera's now() looks the UTC zone up by name.
    export TZDIR=${tzdata}/share/zoneinfo
  '';

  postInstall = ''
    installManPage ./man/man1/mise.1

    installShellCompletion \
      --bash ./completions/mise.bash \
      --fish ./completions/mise.fish \
      --zsh ./completions/_mise

    mkdir -p $out/lib/mise
    touch $out/lib/mise/.disable-self-update
  '';

  passthru.ekapkgs-update.version-regex = "^v([0-9]+\\.[0-9]+\\.[0-9]+)$";

  meta = {
    homepage = "https://mise.jdx.dev";
    description = "Front-end to your dev env";
    changelog = "https://github.com/jdx/mise/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "mise";
  };
})
