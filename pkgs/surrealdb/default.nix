{
  lib,
  rustPlatform,
  fetchFromGitHub,
  cacert,
  cmake,
  pkg-config,
  openssl,
  protobuf,
  testers,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "surrealdb";
  version = "4.0.2";

  src = fetchFromGitHub {
    owner = "surrealdb";
    repo = "surrealdb";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xHSDT7UCWcv4KdVpDyPGoxlwCY6XecfxgBsRoMnZE+k=";
  };

  cargoHash = "sha256-GuFirWm1n+GUWFv9UgFElnThL4KV1K17udspXGJxjvY=";

  postPatch = ''
    # error: linker `aarch64-linux-gnu-gcc` not found
    rm .cargo/config.toml

    # The test servers are started with a cleared environment, so their
    # reqwest client finds no CA roots in the sandbox (no /etc/ssl) and fails
    # with "Could not create http client"; pass the bundle through
    substituteInPlace tests/common/server.rs \
      --replace-fail 'cmd.env_clear();' \
        'cmd.env_clear(); if let Some(v) = std::env::var_os("SSL_CERT_FILE") { cmd.env("SSL_CERT_FILE", v); }'
  '';

  # Do not point the vendored `surrealdb-librocksdb-sys` at corepkgs' rocksdb:
  # the crate binds a specific RocksDB ABI which corepkgs' version does not
  # satisfy, and its generated bindings are not header-compatible. Let the
  # crate build its own bundled RocksDB instead.
  env = {
    PROTOC = "${protobuf}/bin/protoc";
    PROTOC_INCLUDE = "${protobuf}/include";
    RUSTFLAGS = "--cfg surrealdb_unstable";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [ openssl ];

  # Provides SSL_CERT_FILE for the test servers (see postPatch)
  nativeCheckInputs = [ cacert ];

  checkFlags = [
    # requires docker
    "--skip=database_upgrade"
    # timing-sensitive: expects the server to log a query within 10s, which
    # fails on a loaded builder
    "--skip=cli_integration::test_server_second_signal_handling"
  ];

  __darwinAllowLocalNetworking = true;

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    command = "surreal version";
  };

  meta = {
    description = "Scalable, distributed, collaborative, document-graph database, for the realtime web";
    homepage = "https://surrealdb.com/";
    mainProgram = "surreal";
    license = lib.licenses.bsl11;
    platforms = lib.platforms.unix;
  };
})
