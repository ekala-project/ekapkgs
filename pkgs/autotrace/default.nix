{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  gettext,
  intltool,
  pkg-config,
  glib,
  imagemagick,
  libpng,
  pstoedit,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "autotrace";
  version = "0.31.14";

  src = fetchFromGitHub {
    owner = "autotrace";
    repo = "autotrace";
    tag = finalAttrs.version;
    hash = "sha256-0+4T/rZ619rkgZszYDTAsqy0GIQJGCNzsYckQ5+VG5w=";
  };

  nativeBuildInputs = [
    autoreconfHook
    gettext
    intltool
    pkg-config
  ];

  buildInputs = [
    glib
    imagemagick
    libpng
    pstoedit
  ];

  meta = {
    homepage = "https://github.com/autotrace/autotrace";
    description = "Utility for converting bitmap into vector graphics";
    platforms = lib.platforms.unix;
    license = lib.licenses.gpl2;
    mainProgram = "autotrace";
  };
})
