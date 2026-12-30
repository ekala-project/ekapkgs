{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  installShellFiles,
  bzip2,
  openssl,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-make";
  version = "0.38.2";

  src = fetchFromGitHub {
    owner = "sagiegurari";
    repo = "cargo-make";
    tag = finalAttrs.version;
    hash = "sha256-69qjao78tbcUpkysclfWk7r6uIje21OI1c9bR8EEuwE=";
  };

  cargoHash = "sha256-SyLX3XD5ziJV7FyHPZRfSqp8t2Eh8mh5vNU9r3LK7Nk=";

  nativeBuildInputs = [
    pkg-config
    installShellFiles
  ];

  buildInputs = [
    bzip2
    openssl
  ];

  postInstall = ''
    installShellCompletion extra/shell/*.bash
  '';

  # Some tests fail because they need network access.
  # However, Travis ensures a proper build.
  # See also:
  #   https://travis-ci.org/sagiegurari/cargo-make

  meta = {
    description = "Rust task runner and build tool";
    homepage = "https://github.com/sagiegurari/cargo-make";
    changelog = "https://github.com/sagiegurari/cargo-make/blob/${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    mainProgram = "cargo-make";
  };
})
