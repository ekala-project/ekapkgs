{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  installShellFiles,
  getconf,
  dbus,
  elfutils,
  libseccomp,
  systemd,
  stdenv,
  zlib,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "youki";
  version = "0.8.0";

  src = fetchFromGitHub {
    owner = "containers";
    repo = "youki";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7ap9C0vngm8wJBo+s41AcypI2JdmHsv82XUhO4xWfSA=";
  };

  nativeBuildInputs = [
    pkg-config
    installShellFiles
    getconf
  ];

  buildInputs = [
    dbus
    elfutils
    libseccomp
    systemd
    zlib
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd youki \
      --bash <($out/bin/youki completion -s bash) \
      --fish <($out/bin/youki completion -s fish) \
      --zsh <($out/bin/youki completion -s zsh)
  '';

  cargoBuildFlags = [
    "-p"
    "youki"
    "--features"
    "systemd"
  ];

  cargoTestFlags = [
    "-p"
    "youki"
  ];

  cargoHash = "sha256-LmWPZ4j9Yl/C7sN+emR5LPzBLgQ1BS0BeaWKSHuLCNA=";

  meta = {
    description = "Container runtime written in Rust";
    homepage = "https://youki-dev.github.io/youki/";
    changelog = "https://github.com/youki-dev/youki/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
    mainProgram = "youki";
  };
})
