{
  lib,
  stdenv,
  fetchurl,
  openssl,
  ncurses,
  libidn,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "s-nail";
  version = "14.9.25";

  src = fetchurl {
    url = "https://ftp.sdaoden.eu/s-nail-${finalAttrs.version}.tar.xz";
    hash = "sha256-IP8FW+mCm2nUbrxADf5RakDSh9fOgQx0NV1r3Boo2Kk=";
  };

  buildInputs = [
    openssl
    ncurses
    libidn.v2
  ];

  configurePhase = ''
    runHook preConfigure

    make VAL_PREFIX=$out \
         VAL_SYSCONFDIR=$out/etc \
         OPT_AUTOCC=no \
         config

    runHook postConfigure
  '';

  meta = {
    description = "S-nail mail user agent (BSD Mail / POSIX mailx)";
    homepage = "https://www.sdaoden.eu/code.html";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
    mainProgram = "s-nail";
  };
})
