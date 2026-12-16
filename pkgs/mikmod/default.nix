{
  lib,
  stdenv,
  fetchurl,
  libmikmod,
  ncurses,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mikmod";
  version = "3.2.10";

  src = fetchurl {
    url = "mirror://sourceforge/mikmod/mikmod-${finalAttrs.version}.tar.gz";
    hash = "sha256-Rl6Z2J12Jgi30MChA6WO7GjIwormu9GWNUwTQz5A0go=";
  };

  buildInputs = [
    libmikmod
    ncurses
  ];

  # libmikmod-config lives in the dev output, which is not on PATH
  env.LIBMIKMOD_CONFIG = lib.getExe' (lib.getDev libmikmod) "libmikmod-config";

  # The SourceForge project also hosts libmikmod, whose tarballs its file
  # listing advertises; track the player's tags in the upstream git mirror
  passthru.ekapkgs-update = {
    github-repo = "sezero/mikmod";
    version-regex = "^mikmod-([0-9.]+)$";
  };

  meta = {
    description = "Tracker music player for the terminal";
    homepage = "http://mikmod.shlomifish.org/";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    mainProgram = "mikmod";
  };
})
