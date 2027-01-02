{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "wego";
  version = "3.1.1";

  src = fetchFromGitHub {
    owner = "schachmat";
    repo = "wego";
    tag = finalAttrs.version;
    sha256 = "sha256-JUiVYHgXMhRVHgY3XPpyyYFq8+RN2agiqRyAQw0+pQU=";
  };

  vendorHash = "sha256-65xkmL6eokQq36bh4tGsKxpV2B+Spojxc4B66f9FxGM=";

  meta = {
    homepage = "https://github.com/schachmat/wego";
    description = "Weather app for the terminal";
    license = lib.licenses.isc;
    mainProgram = "wego";
  };
})
