{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  openssl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mailsend";
  version = "1.20";

  src = fetchFromGitHub {
    owner = "muquit";
    repo = "mailsend";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3GJ0tS9Oc/4V356aRx9tZtJ8GaC73N2821E1Ftm5m/A=";
  };

  buildInputs = [
    openssl
  ];

  configureFlags = [
    "--with-openssl=${openssl.dev}"
  ];

  patches = [
    # Pull fix pending upstream inclusion for parallel build failures:
    #   https://github.com/muquit/mailsend/pull/165
    (fetchpatch {
      name = "parallel-install.patch";
      url = "https://github.com/muquit/mailsend/commit/acd4ebedbce0e4af3c7b6632f905f73e642ca38c.patch";
      hash = "sha256-p8tNnkU6cMopuP63kVtRbD9aenhzL1EAXlvvFh4fucE=";
    })
  ];

  env.NIX_CFLAGS_COMPILE = "-Wno-error=implicit-function-declaration";

  nativeInstallCheckInputs = [
  ];

  doInstallCheck = true;

  versionCheckProgramArg = "-V";

  meta = {
    description = "CLI email sending tool";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
    homepage = "https://github.com/muquit/mailsend";
    downloadPage = "https://github.com/muquit/mailsend/releases";
    mainProgram = "mailsend";
  };
})
