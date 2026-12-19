{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  pkgsCross,
}:

buildGoModule (finalAttrs: {
  pname = "moor";
  version = "2.19.9";

  src = fetchFromGitHub {
    owner = "walles";
    repo = "moor";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xZ6DcKtA5J+Pckc19aTkb4HFmjw/Lw2c9xADcmHFlJ4=";
  };

  vendorHash = "sha256-T+tkyhe3H84alPCcbtJ4h3CyyeDCaZCCOvPHkGgV8ds=";

  nativeBuildInputs = [ installShellFiles ];

  ldflags = [
    "-s"
    "-w"
    "-X"
    "main.versionString=v${finalAttrs.version}"
  ];

  postInstall = ''
    installManPage ./moor.1
  '';

  passthru = {
    # Disabled: corepkgs' aarch64 cross toolchain currently fails to build
    # (cross glibc 2.42: "invalid use of undefined type 'struct fpsimd_context'").
    # tests.cross-aarch64 = pkgsCross.aarch64-multiplatform.moor;
  };

  meta = {
    description = "Nice-to-use pager for humans";
    homepage = "https://github.com/walles/moor";
    changelog = "https://github.com/walles/moor/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd2WithViews;
    mainProgram = "moor";
    platforms = lib.platforms.unix;
  };
})
