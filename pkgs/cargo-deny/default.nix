{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  zstd,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-deny";
  version = "0.22.3";

  src = fetchFromGitHub {
    owner = "EmbarkStudios";
    repo = "cargo-deny";
    tag = finalAttrs.version;
    hash = "sha256-h6nqXTrinEQ7vf+trzg9z73YSZwzNQyOGzyDxb5VCM8=";
  };

  cargoHash = "sha256-/E5u/ya6wbpzyWHHYsDnoLqd3vyzLOPAlCLIUWHRkWg=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    zstd
  ];

  env = {
    ZSTD_SYS_USE_PKG_CONFIG = true;
  };

  # The integration tests in tests/ resolve example crates against crates.io,
  # git repositories and the advisory database, which needs network access;
  # only run the unit tests
  cargoTestFlags = [
    "--lib"
    "--bins"
  ];

  meta = {
    description = "Cargo plugin for linting your dependencies";
    mainProgram = "cargo-deny";
    homepage = "https://github.com/EmbarkStudios/cargo-deny";
    changelog = "https://github.com/EmbarkStudios/cargo-deny/blob/${finalAttrs.version}/CHANGELOG.md";
    license = with lib.licenses; [
      asl20 # or
      mit
    ];
    platforms = lib.platforms.unix;
  };
})
