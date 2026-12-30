{
  lib,
  stdenv,
  autoreconfHook,
  fetchurl,
  writeShellScript,
  glib,
  gobject-introspection,
  gtk-doc,
  libtool,
  libxml2,
  libxslt,
  openssl,
  pkg-config,
  python3,
  xmlsec,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "lasso";
  version = "2.9.0";

  # git.entrouvert.org rejects automated downloads (403); use the release tarball
  src = fetchurl {
    url = "https://dev.entrouvert.org/releases/lasso/lasso-${finalAttrs.version}.tar.gz";
    hash = "sha256-Y4FsghnfSM3v7MsayzXgQBTKY5W1Jjxwqs1UcOqVw1E=";
  };

  postPatch =
    let
      printVersion = writeShellScript "print-version" ''
        echo -n ${lib.escapeShellArg finalAttrs.version}
      '';
    in
    ''
      cp ${printVersion} tools/git-version-gen
    '';

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    python3
    gobject-introspection
  ];

  buildInputs = [
    glib
    gtk-doc
    libtool
    libxml2
    libxslt
    openssl
    python3.pkgs.six
    xmlsec
    zlib
  ];

  configurePhase = ''
    ./configure --with-pkg-config=$PKG_CONFIG_PATH \
                --disable-perl \
                --prefix=$out
  '';

  meta = {
    homepage = "https://lasso.entrouvert.org/";
    description = "Liberty Alliance Single Sign-On library";
    changelog = "https://git.entrouvert.org/entrouvert/lasso/raw/tag/v${finalAttrs.version}/NEWS";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
  };
})
