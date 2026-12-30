{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "comrak";
  version = "1.5.0";

  src = fetchFromGitHub {
    owner = "kivikakk";
    repo = "comrak";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-AO5VbyO/MHt4NdKZRf73HTK+BL98p1oQ8JsDT2rUDvk=";
  };

  cargoHash = "sha256-d0bfXbKq5YohpKBqC/wsEO0FVErsunqTttlOFmt+Zg4=";

  meta = {
    description = "CommonMark-compatible GitHub Flavored Markdown parser and formatter";
    mainProgram = "comrak";
    homepage = "https://github.com/kivikakk/comrak";
    changelog = "https://github.com/kivikakk/comrak/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.bsd2;
  };
})
