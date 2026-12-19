{
  fetchFromGitHub,
  lib,
  rustPlatform,
  pkg-config,
  openssl,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-leptos";
  version = "0.3.13";

  src = fetchFromGitHub {
    owner = "leptos-rs";
    repo = "cargo-leptos";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6GGfy6zaWBGSDu/BIpPSUfy3QottSjf5iXdra9TNvTQ=";
  };

  cargoHash = "sha256-LDD7C1QrCDG63+HnyMYa7cpBszhdJkj+PoccgVkBZr8=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ openssl ];

  env = {
    OPENSSL_NO_VENDOR = 1;
  };

  # https://github.com/leptos-rs/cargo-leptos#dependencies
  buildFeatures = [ "no_downloads" ];

  checkFlags = [
    # Run `cargo metadata` on the example projects, which resolves their own
    # dependencies (leptos, actix-files, ...) from crates.io: needs network
    "--skip=compile::tests::test_extra_build_args"
    "--skip=compile::tests::test_extra_cargo_args"
    "--skip=compile::tests::test_project_dev"
    "--skip=compile::tests::test_project_release"
    "--skip=compile::tests::test_workspace_project1"
    "--skip=compile::tests::test_workspace_project2"
    "--skip=config::tests::test_workspace"
    "--skip=config::tests::test_workspace_bin_args_project2"
    "--skip=config::tests::test_workspace_in_subdir_project2"
    "--skip=config::tests::test_workspace_project1"
    "--skip=config::tests::test_workspace_project2"
  ];

  meta = {
    description = "Build tool for the Leptos web framework";
    mainProgram = "cargo-leptos";
    homepage = "https://github.com/leptos-rs/cargo-leptos";
    changelog = "https://github.com/leptos-rs/cargo-leptos/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
})
