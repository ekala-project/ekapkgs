{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "just-lsp";
  version = "0.12.0";

  src = fetchFromGitHub {
    owner = "terror";
    repo = "just-lsp";
    tag = finalAttrs.version;
    hash = "sha256-0nYjiIrp30p4Rdo9f/Y/ZCOwgd8UsmhiqOZzzQDkHtM=";
  };

  cargoHash = "sha256-wMK+Wwmf6h4kdCBIyT84djpVCHgCNeKPuFEay7ZeCe8=";

  meta = {
    description = "Language server for just";
    homepage = "https://github.com/terror/just-lsp";
    changelog = "https://github.com/terror/just-lsp/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.cc0;
    mainProgram = "just-lsp";
  };
})
