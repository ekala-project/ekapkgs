{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "comrak";
  version = "1.3.0";

  src = fetchFromGitHub {
    owner = "kivikakk";
    repo = "comrak";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-3jlHYjyAUNoUDBwL6x+AB8fD4HtfwPSt5DEU3mfcRnY=";
  };

  cargoHash = "sha256-rK8VP2yZPcQ9eMXUBXtgxQ4e8N+yKebiXZctfosyvII=";

  meta = {
    description = "CommonMark-compatible GitHub Flavored Markdown parser and formatter";
    mainProgram = "comrak";
    homepage = "https://github.com/kivikakk/comrak";
    changelog = "https://github.com/kivikakk/comrak/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.unix;
  };
})
