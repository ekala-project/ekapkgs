{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-machete";
  version = "0.10.1";

  src = fetchFromGitHub {
    owner = "bnjbvr";
    repo = "cargo-machete";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EwfyIqwoZgxBPrC7OItztT3HWJyls1N/4r05AcC1334=";
  };

  cargoHash = "sha256-Fnje7FbIbfVFpb+UvyKN2P7aoxUGLrmTPsea6nbM8I8=";

  # these tests run `cargo metadata` on the fixture crates in integration-tests/,
  # which resolves their dependencies from crates.io (no network in the sandbox)
  checkFlags = [
    "--skip=search_unused::test_crate_renaming_works"
    "--skip=search_unused::test_excluded_nested_workspace_gets_own_metadata"
    "--skip=search_unused::test_false_positive_macro_use"
    "--skip=search_unused::test_ignore_deps_works"
    "--skip=search_unused::test_ignore_deps_workspace_works"
    "--skip=search_unused::test_just_unused"
    "--skip=search_unused::test_just_unused_with_manifest"
    "--skip=search_unused::test_multi_key_dep"
    "--skip=search_unused::test_nested_workspace_root"
    "--skip=search_unused::test_unused_kebab_spec"
    "--skip=search_unused::test_unused_renamed_in_registry"
    "--skip=search_unused::test_unused_renamed_in_spec"
    "--skip=search_unused::test_with_bench"
    "--skip=search_unused::test_workspace_members_share_metadata"
  ];

  meta = {
    description = "Cargo tool that detects unused dependencies in Rust projects";
    mainProgram = "cargo-machete";
    homepage = "https://github.com/bnjbvr/cargo-machete";
    changelog = "https://github.com/bnjbvr/cargo-machete/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
})
