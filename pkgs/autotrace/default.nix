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
  version = "0.40.1";

  src = fetchFromGitHub {
    owner = "autotrace";
    repo = "autotrace";
    tag = finalAttrs.version;
    hash = "sha256-PVqSacal6CmI4kRND1ij+kWywGivSURO7CoyMQwKjuQ=";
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

  # Upstream also has `travis-YYYYMMDD.N` CI snapshot tags; only track release tags
  passthru.ekapkgs-update.version-regex = "^([0-9]+\\.[0-9]+(?:\\.[0-9]+)?)$";

  meta = {
    homepage = "https://github.com/autotrace/autotrace";
    description = "Utility for converting bitmap into vector graphics";
    platforms = lib.platforms.unix;
    license = lib.licenses.gpl2;
    mainProgram = "autotrace";
  };
})
