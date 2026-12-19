{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "just-lsp";
  version = "0.13.0";

  src = fetchFromGitHub {
    owner = "terror";
    repo = "just-lsp";
    tag = finalAttrs.version;
    hash = "sha256-FkmFZI68q402ix5oL+wpQugIveeXV2cZLJrQTRV6T/0=";
  };

  cargoHash = "sha256-6WtVh37BPIIlDRjPQG8pLUm7nsIvTS8HHl2wrwB166M=";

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
    platforms = lib.platforms.unix;
  };
})
