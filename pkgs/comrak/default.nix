{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "comrak";
  version = "1.4.0";

  src = fetchFromGitHub {
    owner = "kivikakk";
    repo = "comrak";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-S6XD580ak0/N42o6m6kgcahU2h3gZ9vPR7sWY5f+5aA=";
  };

  cargoHash = "sha256-7Lq5wBcFBPuCRcOWSUro1Y4BRIKGInLgN530yV2GMgs=";

  meta = {
    description = "CommonMark-compatible GitHub Flavored Markdown parser and formatter";
    mainProgram = "comrak";
    homepage = "https://github.com/kivikakk/comrak";
    changelog = "https://github.com/kivikakk/comrak/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.bsd2;
    platforms = lib.platforms.unix;
  };
})
