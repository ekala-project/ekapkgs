{
  lib,
  rustPlatform,
  fetchFromGitHub,
  cmake,
  pkg-config,
  openssl,
  git,
  openssh,
  procps,
  python3,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "jcode";
  version = "1.12.2";

  src = fetchFromGitHub {
    owner = "1jehuang";
    repo = "jcode";
    tag = "v${finalAttrs.version}";
    hash = "sha256-HxvjuZUyAxj194SI+TFg12qpqe6SsblFjZkdo+xXc70=";
  };

  cargoHash = "sha256-kWS2r88+T+GnXI05VWMu/nTSu5Le9MUf/bfaSOnlE+E=";

  # .cargo/config.toml caps builds at 4 jobs; let Nix parallelism decide.
  postPatch = ''
    rm .cargo/config.toml
  '';

  # aws-lc-sys (rustls provider) needs cmake; imap's default native-tls backend
  # links against system openssl.
  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [ openssl ];

  env.JCODE_RELEASE_BUILD = "1";

  nativeCheckInputs = [
    git
    openssh # ssh-keygen
    procps # ps, pgrep
    python3
    writableTmpDirAsHomeHook
  ];

  # The cloud tests run their fixture scripts with PATH=<mocks>:/usr/bin:/bin;
  # keep the mocks first and append the build's PATH instead.
  preCheck = ''
    substituteInPlace src/cli/cloud_managed_tests.rs src/cli/cloud_move/transport/tests.rs \
      --replace-fail ':/usr/bin:/bin"' ":$PATH\""
    substituteInPlace src/cli/cloud_managed_tests.rs \
      --replace-fail /usr/bin/mv "$(command -v mv)"
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  meta = {
    description = "RAM-efficient coding agent TUI with multi-model support and swarm coordination";
    homepage = "https://github.com/1jehuang/jcode";
    changelog = "https://github.com/1jehuang/jcode/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "jcode";
    platforms = lib.platforms.unix;
  };
})
