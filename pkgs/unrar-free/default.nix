{
  lib,
  stdenv,
  argp-standalone,
  fetchFromGitLab,
  autoreconfHook,
  libarchive,
  pkg-config,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "unrar-free";
  version = "0.8.0";

  src = fetchFromGitLab {
    owner = "bgermann";
    repo = "unrar-free";
    tag = finalAttrs.version;
    hash = "sha256-FpOzed1QT31ataUDI9yhcPzHrwXOU3TtB47cja9XRNQ=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    libarchive
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    argp-standalone
  ];

  env.NIX_LDFLAGS = lib.optionalString stdenv.hostPlatform.isDarwin "-largp";

  setupHook = ./setup-hook.sh;

  meta = {
    description = "Free utility to extract files from RAR archives";
    longDescription = ''
      unrar-free is a free software version of the non-free unrar utility.

      This program is a simple command-line front-end to libarchive, and can list
      and extract RAR archives but also other formats supported by libarchive.

      It does not rival the non-free unrar in terms of features, but
      special care has been taken to ensure it meets most user's needs.
    '';
    homepage = "https://gitlab.com/bgermann/unrar-free";
    license = lib.licenses.gpl2Plus;
    mainProgram = "unrar-free";
    platforms = lib.platforms.unix;
  };
})
