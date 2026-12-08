{
  lib,
  fetchFromGitHub,
  rustPlatform,
  pkg-config,
  openssl,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sccache";
  version = "0.21.0";

  src = fetchFromGitHub {
    owner = "mozilla";
    repo = "sccache";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-WkR7oVSVpr2RAiRULr0EEHZwb4zuZEvNVJthgxThmoI=";
  };

  cargoHash = "sha256-sFEYobNmhdfTQt+uXHQQx4RnQmmc0nB2bJToqauV1es=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    openssl
  ];

  # the fake rustc of the sccache_rustc tests is a `#!/usr/bin/env sh` script
  postPatch = ''
    substituteInPlace tests/sccache_rustc.rs \
      --replace-fail '#!/usr/bin/env sh' '#!/bin/sh'
  '';

  checkFlags = [
    # spawns /usr/bin/env, which does not exist in the sandbox
    "--skip=compiler::compiler::test::test_single_compile_command_uses_only_client_env"
    # build tests/test-crate, whose dependency (itoa 0.3.4) is fetched from
    # crates.io and not vendored
    "--skip=test_cache_hit_rate"
    "--skip=test_adv_cache_hit_rate"
    "--skip=test_rust_cargo"
  ];

  # Tests fail because of client server setup which is not possible inside the
  # pure environment, see https://github.com/mozilla/sccache/issues/460

  meta = {
    description = "Ccache with Cloud Storage";
    mainProgram = "sccache";
    homepage = "https://github.com/mozilla/sccache";
    changelog = "https://github.com/mozilla/sccache/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
  };
})
