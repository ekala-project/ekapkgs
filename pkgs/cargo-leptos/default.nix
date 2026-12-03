{
  fetchFromGitHub,
  lib,
  rustPlatform,
  pkg-config,
  openssl,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cargo-leptos";
  version = "0.3.13";

  src = fetchFromGitHub {
    owner = "leptos-rs";
    repo = "cargo-leptos";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6GGfy6zaWBGSDu/BIpPSUfy3QottSjf5iXdra9TNvTQ=";
  };

  cargoHash = "sha256-LDD7C1QrCDG63+HnyMYa7cpBszhdJkj+PoccgVkBZr8=";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ openssl ];

  env = {
    OPENSSL_NO_VENDOR = 1;
  };

  # https://github.com/leptos-rs/cargo-leptos#dependencies
  buildFeatures = [ "no_downloads" ];

  meta = {
    description = "Build tool for the Leptos web framework";
    mainProgram = "cargo-leptos";
    homepage = "https://github.com/leptos-rs/cargo-leptos";
    changelog = "https://github.com/leptos-rs/cargo-leptos/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
  };
})
