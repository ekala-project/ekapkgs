{
  lib,
  rustPlatform,
  fetchFromGitHub,
  protobuf,
  pkg-config,
  openssl,
  rust-jemalloc-sys,
  rust-jemalloc-sys-unprefixed,
  versionCheckHook,
  cacert,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "qdrant";
  version = "1.20.3";

  src = fetchFromGitHub {
    owner = "qdrant";
    repo = "qdrant";
    tag = "v${finalAttrs.version}";
    hash = "sha256-DemNcG6HrRC3aLARZXRFcjh3nVSQu67yzsucwN+tLJ8=";
  };

  cargoHash = "sha256-svNYp5fe9GU6V+fAYLoRPzHfdNPP755PoNFPO4TS+qE=";

  nativeBuildInputs = [
    protobuf
    rustPlatform.bindgenHook
    pkg-config
  ];

  buildInputs = [
    openssl
    rust-jemalloc-sys
    rust-jemalloc-sys-unprefixed
  ];

  # Needed to get openssl-sys to use pkg-config.
  env.OPENSSL_NO_VENDOR = 1;

  # Fix cargo-auditable issue with `bench_rocksdb = ["dep:rocksdb"]`
  auditable = false;

  __darwinAllowLocalNetworking = true;

  # The TLS client tests build reqwest/tonic clients that load the system CA
  # store, which the sandbox lacks.
  nativeCheckInputs = [ cacert ];

  nativeInstallCheckInputs = [ versionCheckHook ];

  doInstallCheck = true;

  meta = {
    description = "Vector Search Engine for the next generation of AI applications";
    longDescription = ''
      Expects a config file at config/config.yaml with content similar to
      https://github.com/qdrant/qdrant/blob/master/config/config.yaml
    '';
    homepage = "https://github.com/qdrant/qdrant";
    license = lib.licenses.asl20;
    mainProgram = "qdrant";
    platforms = lib.platforms.unix;
  };
})
