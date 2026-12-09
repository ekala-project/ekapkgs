{
  lib,
  stdenv,
  fetchFromGitHub,
  fpc,
  libX11,
  libXi,
  gtk2,
  glib,
  pango,
  atk ? null,
  gdk-pixbuf,
  pkg-config,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "lazarus";
  version = "3.6";

  src = fetchFromGitHub {
    owner = "fpc";
    repo = "Lazarus";
    tag = "lazarus_${lib.replaceStrings [ "." ] [ "_" ] finalAttrs.version}";
    hash = "sha256-+ANj6rmK9QzgeEcnKOlejNi9FtCdtrHt24LcgszTNUE=";
  };

  nativeBuildInputs = [
    fpc
    pkg-config
  ];

  buildInputs = [
    libX11
    libXi
    gtk2
    glib
    pango
    atk
    gdk-pixbuf
  ];

  makeFlags = [
    "FPC=fpc"
    "PP=fpc"
    "INSTALL_PREFIX=$(out)"
    "INSTALL_DATAROOTDIR=$(out)/share"
    "LAZARUS_INSTALL_DIR=$(out)/share/lazarus"
  ];

  hardeningDisable = [ "format" ];

  enableParallelBuilding = false;

  buildFlags = [ "bigide" ];

  preInstall = ''
    mkdir -p $out/bin $out/share/lazarus
  '';

  # Releases are tagged lazarus_X_Y, but the repo also has main_X_99
  # (development) tags and version-regex cannot turn X_Y into X.Y. toString:
  # the updater runs the script in place, without copying it to the store
  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "Lazarus IDE for Free Pascal";
    homepage = "https://www.lazarus-ide.org/";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    mainProgram = "lazarus-ide";
  };
})
