{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  openssl,
  perl,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "code2prompt";
  version = "5.0.0";

  src = fetchFromGitHub {
    owner = "mufeedvh";
    repo = "code2prompt";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xaYwQpE5FYRZ+bKsZsHSXL3NAWOVg/9/AaLDpFntNf4=";
  };

  cargoHash = "sha256-BmQWANSGPwfot6mYdCKr4ic/nbCTLGRK8DMlsMErPLc=";

  nativeBuildInputs = [
    pkg-config
    perl
  ];

  buildInputs = [
    openssl
  ];

  meta = {
    description = "CLI tool that converts your codebase into a single LLM prompt with a source tree, prompt templating, and token counting";
    homepage = "https://github.com/mufeedvh/code2prompt";
    license = lib.licenses.mit;
    mainProgram = "code2prompt";
  };
})
