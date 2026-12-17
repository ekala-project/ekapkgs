{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "viu";
  version = "1.7.0";

  src = fetchFromGitHub {
    owner = "atanunq";
    repo = "viu";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kHSDLCfkkp9qCTNdWbT33tlnQgyEb57ZRZcWCdYPq7c=";
  };

  cargoHash = "sha256-AzvvTGJPVXcietfnnqVwblXfTO+8jDdiFPQs5cTITU4=";

  meta = {
    description = "Command-line application to view images from the terminal written in Rust";
    homepage = "https://github.com/atanunq/viu";
    license = lib.licenses.mit;
    mainProgram = "viu";
  };
})
