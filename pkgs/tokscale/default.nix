{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  openssl,
  testers,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tokscale";
  version = "4.24.0";

  src = fetchFromGitHub {
    owner = "junhoyeo";
    repo = "tokscale";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7OsuFS1QZI1kk7wM88dMJMCPsq7oP689IWHw9jh/GC8=";
  };

  cargoHash = "sha256-NLJabMhve2L7vX4bYFmZci9Z1hSTf1+em+eEXCEV6BQ=";

  env.OPENSSL_NO_VENDOR = "1";

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ openssl ];

  # Tests need network access.

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    version = finalAttrs.version;
  };

  meta = {
    description = "CLI and TUI for AI token usage analytics";
    homepage = "https://github.com/junhoyeo/tokscale";
    changelog = "https://github.com/junhoyeo/tokscale/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "tokscale";
    platforms = lib.platforms.unix;
  };
})
