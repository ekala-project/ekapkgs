{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "wego";
  version = "3.1";

  src = fetchFromGitHub {
    owner = "schachmat";
    repo = "wego";
    tag = finalAttrs.version;
    sha256 = "sha256-2wQQCSG6i/R/ffoUVoIz+FO/B867kbkhMK4rZVWNh5w=";
  };

  vendorHash = "sha256-5+CmThFRLRWSc6kJEY/eiQ6LwL7LM6BLTvaIBnLXxjY=";

  meta = {
    homepage = "https://github.com/schachmat/wego";
    description = "Weather app for the terminal";
    license = lib.licenses.isc;
    mainProgram = "wego";
  };
})
