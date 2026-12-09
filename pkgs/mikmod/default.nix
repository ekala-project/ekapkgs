{
  lib,
  stdenv,
  fetchurl,
  libmikmod,
  ncurses,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mikmod";
  version = "3.2.9";

  src = fetchurl {
    url = "mirror://sourceforge/mikmod/mikmod-${finalAttrs.version}.tar.gz";
    sha256 = "sha256-IUwQqjAZgHoesmsscJWS9j28wAtymFqoak+3rDzYuQE=";
  };

  buildInputs = [
    libmikmod
    ncurses
  ];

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
