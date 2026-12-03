{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  gtk2,
  hamlib_4,
  gtk3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "grig";
  version = "0.9.1";

  src = fetchFromGitHub {
    owner = "fillods";
    repo = "grig";
    rev = "GRIG-${lib.replaceStrings [ "." ] [ "_" ] finalAttrs.version}";
    sha256 = "sha256-LnK9MJJKl9HyoHkgh7Z630v/gqz8HJftfhbPgPW6UhU=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    gtk3.wrapGAppsHook
  ];

  buildInputs = [
    hamlib_4
    gtk2
  ];

  meta = {
    description = "Simple Ham Radio control (CAT) program based on Hamlib";
    mainProgram = "grig";
    longDescription = ''
      Grig is a graphical user interface for the Ham Radio Control Libraries.
      It is intended to be simple and generic, presenting the user with the
      same interface regardless of which radio they use.
    '';
    homepage = "https://groundstation.sourceforge.net/grig/";
    license = lib.licenses.gpl2;
    platforms = lib.platforms.linux;
  };
})
