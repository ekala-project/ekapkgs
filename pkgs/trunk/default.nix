{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  cacert,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "trunk";
  version = "0.22.2";

  src = fetchFromGitHub {
    owner = "trunk-rs";
    repo = "trunk";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gQaUAY3A8LSIMjhO+9ch8yrswxkl+NqUrjeLekDR1ec=";
  };

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ openssl ];

  # tests::tls_provider_is_configured_for_reqwest loads the system CA certificates
  nativeCheckInputs = [ cacert ];

  # The builder exports an empty RUST_LOG, which silences trunk's log output;
  # tests/node_packages.rs checks for its "skipping link" warnings
  preCheck = ''
    unset RUST_LOG
  '';

  checkFlags = [ "--skip=tools::tests::download_and_install_binaries" ];

  cargoHash = "sha256-VkRN5kUQODutEu8uS495lLu5o5KlIaP6ATpA1/ugI0w=";

  meta = {
    homepage = "https://github.com/trunk-rs/trunk";
    description = "Build, bundle & ship your Rust WASM application to the web";
    mainProgram = "trunk";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
  };
})
