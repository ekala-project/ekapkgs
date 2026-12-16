{
  lib,
  rustPlatform,
  fetchFromGitHub,
  git,
  pkg-config,
  libgit2,
  openssl,
  rustfmt,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-generate";
  version = "0.26.1";

  src = fetchFromGitHub {
    owner = "cargo-generate";
    repo = "cargo-generate";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Hzt8q0rsqCY0TZPpHnWrISVvH/s7hMp8ul+6xlt6HO8=";
  };

  cargoHash = "sha256-NR9NS7aRbIsIrGW2c4n3ksdJzCQ9yrkT4/4dIQ725aA=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    libgit2
    openssl
  ];

  # post_processing::fmt tests format generated files with rustfmt; the
  # integration tests create template repositories with git
  nativeCheckInputs = [
    git
    rustfmt
  ];

  # The integration tests need a user name and a git identity
  preCheck = ''
    export HOME=$(mktemp -d) USER=nixbld
    git config --global user.name nixbld
    git config --global user.email nixbld@localhost
    git config --global init.defaultBranch main
  '';

  buildNoDefaultFeatures = true;

  checkFlags = [
    "--skip=favorites::favorites_default_to_git_if_not_defined"
    "--skip=git_instead_of::should_read_the_instead_of_config_and_rewrite_an_git_at_url_to_https"
    "--skip=git_instead_of::should_read_the_instead_of_config_and_rewrite_an_ssh_url_to_https"
    "--skip=git_over_ssh::it_should_retrieve_the_private_key_from_ssh_agent"
    "--skip=git_over_ssh::it_should_support_a_public_repo"
    "--skip=git_over_ssh::it_should_use_a_ssh_key_provided_by_identity_argument"
    "--skip=hooks_and_rhai::it_fails_when_a_system_command_returns_non_zero_exit_code"
  ];

  env = {
    LIBGIT2_NO_VENDOR = 1;
  };

  meta = {
    description = "Tool to generate a new Rust project by leveraging a pre-existing git repository as a template";
    mainProgram = "cargo-generate";
    homepage = "https://github.com/cargo-generate/cargo-generate";
    changelog = "https://github.com/cargo-generate/cargo-generate/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = with lib.licenses; [
      asl20
      mit
    ];
  };
})
