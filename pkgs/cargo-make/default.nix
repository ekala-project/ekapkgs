{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  installShellFiles,
  bzip2,
  openssl,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-make";
  version = "0.38.2";

  src = fetchFromGitHub {
    owner = "sagiegurari";
    repo = "cargo-make";
    tag = finalAttrs.version;
    hash = "sha256-69qjao78tbcUpkysclfWk7r6uIje21OI1c9bR8EEuwE=";
  };

  cargoHash = "sha256-SyLX3XD5ziJV7FyHPZRfSqp8t2Eh8mh5vNU9r3LK7Nk=";

  nativeBuildInputs = [
    pkg-config
    installShellFiles
  ];

  buildInputs = [
    bzip2
    openssl
  ];

  postInstall = ''
    installShellCompletion extra/shell/*.bash
  '';

  # These tests need network access, rustup, a git checkout named
  # "cargo-make", or the CARGO_MAKE_* environment that upstream's suite
  # expects to be set by running under `cargo make` itself.
  checkFlags = [
    "--exact"
  ]
  ++ map (t: "--skip=${t}") [
    "condition::condition_test::validate_condition_for_step_both_valid_and"
    "condition::condition_test::validate_criteria_invalid_file_not_exists"
    "condition::condition_test::validate_criteria_valid_file_exists"
    "condition::condition_test::validate_criteria_valid_os"
    "condition::condition_test::validate_file_exists_partial_invalid_with_any"
    "condition::condition_test::validate_file_exists_valid"
    "condition::condition_test::validate_file_exists_valid_with_any"
    "condition::condition_test::validate_file_not_exists_invalid"
    "condition::condition_test::validate_file_not_exists_invalid_with_any"
    "condition::condition_test::validate_file_not_exists_partial_invalid"
    "condition::condition_test::validate_files_modified_same_timestamp"
    "condition::condition_test::validate_os_valid"
    "descriptor::makefiles::mod_test::makefile_audit_test"
    "descriptor::makefiles::mod_test::makefile_coverage_kcov_test"
    "descriptor::makefiles::mod_test::makefile_outdated_test"
    "environment::mod_test::get_base_directory_name_valid"
    "installer::cargo_plugin_installer::cargo_plugin_installer_test::install_crate_already_installed_cargo_make"
    "installer::cargo_plugin_installer::cargo_plugin_installer_test::install_crate_already_installed_cargo_make_without_check"
    "installer::cargo_plugin_installer::cargo_plugin_installer_test::is_crate_installed_true_plugin"
    "installer::crate_installer::crate_installer_test::install_already_installed_crate_only_min_version_equal"
    "installer::crate_installer::crate_installer_test::install_already_installed_crate_only_min_version_smaller"
    "installer::crate_installer::crate_installer_test::install_already_installed_crate_only_version_equal"
    "installer::crate_installer::crate_installer_test::install_test_with_toolchain_test"
    "installer::crate_installer::crate_installer_test::invoke_cargo_install_with_toolchain_test"
    "installer::crate_version_check::crate_version_check_test::get_crate_version_for_rustup_component"
    "installer::crate_version_check::crate_version_check_test::is_min_version_valid_newer_version"
    "installer::crate_version_check::crate_version_check_test::is_min_version_valid_same_version"
    "installer::crate_version_check::crate_version_check_test::is_version_valid_newer_version"
    "installer::crate_version_check::crate_version_check_test::is_version_valid_old_version"
    "installer::crate_version_check::crate_version_check_test::is_version_valid_same_version"
    "installer::rustup_component_installer::rustup_component_installer_test::install_with_toolchain_test"
    "installer::rustup_component_installer::rustup_component_installer_test::is_installed_with_toolchain_non_zero"
    "io::io_test::get_path_list_dirs_with_gitignore"
    "scriptengine::mod_test::invoke_rust_runner"
    "toolchain::toolchain_test::get_cargo_binary_path_valid"
    "toolchain::toolchain_test::wrap_command_empty_args"
    "toolchain::toolchain_test::wrap_command_none_args"
    "toolchain::toolchain_test::wrap_command_with_args"
    "toolchain::toolchain_test::wrap_command_with_args_and_simple_variable_toolchain"
  ];

  meta = {
    description = "Rust task runner and build tool";
    homepage = "https://github.com/sagiegurari/cargo-make";
    changelog = "https://github.com/sagiegurari/cargo-make/blob/${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    mainProgram = "cargo-make";
  };
})
