{
  lib,
  fetchFromGitHub,
  rustPlatform,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "jql";
  version = "9.0.6";

  src = fetchFromGitHub {
    owner = "yamafaktory";
    repo = "jql";
    tag = "jql-v${finalAttrs.version}";
    hash = "sha256-XiWhvY6xTxGsM92nL0RfTUJND0dCKIRfHVPMyHfnpss=";
  };

  cargoHash = "sha256-98BVDVinXPyAqbucLEnmYICNrdyD2MYesGWiLH/gIKU=";

  # The Nix builder's stdout is a terminal, so jql colors its output; the
  # tests in crates/jql/src/main.rs compare against plain JSON
  preCheck = ''
    export NO_COLOR=1
  '';

  meta = {
    description = "JSON Query Language CLI tool built with Rust";
    homepage = "https://github.com/yamafaktory/jql";
    changelog = "https://github.com/yamafaktory/jql/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      asl20
      mit
    ];
    mainProgram = "jql";
  };
})
