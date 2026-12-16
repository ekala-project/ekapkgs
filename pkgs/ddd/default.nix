{
  lib,
  stdenv,
  fetchurl,
  motif,
  ncurses,
  libx11,
  libxt,
  libxpm,
  libxft,
  tinyxml-2,
  gdb,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ddd";
  version = "3.5.0";

  src = fetchurl {
    url = "mirror://gnu/ddd/ddd-${finalAttrs.version}.tar.gz";
    hash = "sha256-RYqgWPayh718N0Obu5tu7waN2uxwRvNOE+28F1JFak4=";
  };

  postPatch = ''
    substituteInPlace ddd/x11/Ddd.in \
      --replace-fail 'debuggerCommand:' 'debuggerCommand: ${gdb}/bin/gdb'
  '';

  buildInputs = [
    motif
    ncurses
    libx11
    libxt
    libxpm
    libxft
    tinyxml-2
  ];

  meta = {
    changelog = "https://www.gnu.org/software/ddd/news.html";
    description = "Graphical front-end for command-line debuggers";
    homepage = "https://www.gnu.org/software/ddd";
    license = lib.licenses.gpl3Only;
    mainProgram = "ddd";
    platforms = lib.platforms.unix;
  };
})
