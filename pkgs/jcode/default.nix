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
  version = "1.11.8";

  src = fetchFromGitHub {
    owner = "1jehuang";
    repo = "jcode";
    tag = "v${finalAttrs.version}";
    hash = "sha256-x9tMdGpF9NmEyxSnQ0sRwz/c5sIBTUPTEY7bA0RXnuQ=";
  };

  cargoHash = "sha256-YYi4bAY33uK12gGs+alQL1o+FYbWWt7BnEZHaOj1k1U=";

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
