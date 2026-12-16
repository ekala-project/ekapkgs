{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "just-lsp";
  version = "0.13.1";

  src = fetchFromGitHub {
    owner = "terror";
    repo = "just-lsp";
    tag = finalAttrs.version;
    hash = "sha256-1z59ATkXxASLir2NgMSqu8QD0oWKekBl7G5rDuXL31Q=";
  };

  cargoHash = "sha256-benQp2YxU4S3wPH5QAkb+D82Zwi1Z7Twef63/StFg/w=";

  checkFlags = [
    # Expects the panic of a `debug_assert!`, which is compiled out of the
    # release-mode test build
    "--skip=tree_walker::tests::find_unknown_kind"
  ];

  meta = {
    description = "Language server for just";
    homepage = "https://github.com/terror/just-lsp";
    changelog = "https://github.com/terror/just-lsp/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.cc0;
    mainProgram = "just-lsp";
  };
})
