{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  sqlite,
  zstd,
  dbus,
  stdenv,
  testers,
  git,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "but";
  version = "0.23.5";

  src = fetchFromGitHub {
    owner = "gitbutlerapp";
    repo = "gitbutler";
    tag = "release/${finalAttrs.version}";
    hash = "sha256-xqSdMwsAzWNiSQOkCHeq9AMnBrdjBzaddwxKeonawBQ=";
  };

  cargoHash = "sha256-mFpY/OI8ycJ2hzFcFU4VZOuzi6i1rGXROshAyrXs2dI=";

  # Upstream pins a specific stable channel; allow building with nixpkgs' rustc.
  postPatch = ''
    rm -f rust-toolchain.toml
  '';

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    openssl
    sqlite
    zstd
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ dbus ];

  env = {
    VERSION = finalAttrs.version;
    CHANNEL = "release";
    OPENSSL_NO_VENDOR = "1";
    ZSTD_SYS_USE_PKG_CONFIG = "1";
    TS_RS_EXPORT_DIR = "/build/ts-rs";
  };

  cargoBuildFlags = [ "--package=but" ];
  # Test only the CLI: the rest of the workspace (the Tauri app) needs GTK/glib.
  cargoTestFlags = [ "--package=but" ];

  buildFeatures = [ "but/packaged-but-distribution" ];

  # The tests create their fixture repositories with git.
  nativeCheckInputs = [ git ];

  checkFlags = [
    # These pick the test-only `echo`/`touch` programs, which exist only with
    # debug_assertions; the checks run with the release profile.
    "--skip=command::legacy::status::tui::tests::open_tests"
    # Expects the unversioned "dev" build; we set VERSION.
    "--skip=command::skill::serve::skill_check_update_keeps_a_stale_stub_a_stub"
  ];

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  versionCheckProgramArg = "--version";

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    version = finalAttrs.version;
  };

  meta = {
    description = "GitButler CLI: virtual branches and AI-assisted Git workflow from the terminal";
    homepage = "https://github.com/gitbutlerapp/gitbutler";
    changelog = "https://github.com/gitbutlerapp/gitbutler/releases/tag/release/${finalAttrs.version}";
    license = lib.licenses.fsl11Mit;
    mainProgram = "but";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
