{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  ncurses,
  pkg-config,
  texinfo,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "robotfindskitten";
  version = "3.0000000.726";

  src = fetchFromGitHub {
    owner = "robotfindskitten";
    repo = "robotfindskitten";
    tag = finalAttrs.version;
    hash = "sha256-N5mdO9RNVI+d7OCZzzGcPLVpWVqL43R8g82Hu9QnApU=";
  };

  outputs = [
    "out"
    "man"
    "info"
  ];

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    texinfo
  ];

  buildInputs = [
    ncurses
  ];

  makeFlags = [
    "execgamesdir=$(out)/bin"
  ];

  postInstall = ''
    install -Dm644 nki/vanilla.nki -t $out/share/games/robotfindskitten/
  '';

  # The v1600003.* tags are historical pre-1.0 releases, not newer ones
  passthru.ekapkgs-update.version-regex = "^([0-9]+\\.[0-9]+\\.[0-9]+)$";

  meta = {
    description = "Yet another zen simulation; A simple find-the-kitten game";
    homepage = "http://robotfindskitten.org/";
    license = lib.licenses.gpl2Plus;
    mainProgram = "robotfindskitten";
    platforms = lib.platforms.unix;
  };
})
