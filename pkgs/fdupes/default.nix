{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  ncurses,
  pcre2,
  sqlite,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fdupes";
  version = "2.5.2";

  src = fetchFromGitHub {
    owner = "adrianlopezroche";
    repo = "fdupes";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tRy0yE+VUtF+osW/7Km3ghMq4WIevwgBRowK0hcu2+8=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    ncurses
    pcre2
    sqlite
  ];

  meta = {
    description = "Identifies duplicate files residing within specified directories";
    homepage = "https://github.com/adrianlopezroche/fdupes";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    mainProgram = "fdupes";
  };
})
