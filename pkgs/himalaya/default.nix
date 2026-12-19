{
  lib,
  buildFeatures ? [ ],
  buildNoDefaultFeatures ? false,
  fetchFromGitHub,
  installShellFiles,
  openssl,
  pkg-config,
  rustPlatform,
  stdenv,
}:

let
  version = "3.0.0";
  withOpenssl = stdenv.hostPlatform.isLinux && builtins.elem "native-tls" buildFeatures;
in
rustPlatform.buildRustPackage {
  inherit
    version
    buildFeatures
    buildNoDefaultFeatures
    ;
  pname = "himalaya";

  src = fetchFromGitHub {
    owner = "pimalaya";
    repo = "himalaya";
    tag = "v${version}";
    hash = "sha256-cFWCnXgFFQ8ciyhGhJXRKaOvCRBDtuUMBjZSsgLAQio=";
  };

  cargoHash = "sha256-uMdU0l5A/BYPNyJt1Oh2MH+0xTxwwpZ9W6u/mH8a+Zk=";

  env.OPENSSL_NO_VENDOR = 1;

  nativeBuildInputs = [
    pkg-config
    installShellFiles
  ];

  buildInputs = lib.optional withOpenssl openssl;

  meta = {
    description = "CLI to manage emails";
    mainProgram = "himalaya";
    homepage = "https://github.com/pimalaya/himalaya";
    changelog = "https://github.com/pimalaya/himalaya/blob/v${version}/CHANGELOG.md";
    license = with lib.licenses; [
      asl20
      mit
    ];
    platforms = lib.platforms.unix;
  };
}
