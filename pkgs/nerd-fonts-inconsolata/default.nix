{
  lib,
  buildNerdFont,
}:

buildNerdFont {
  pname = "nerd-fonts-inconsolata";
  version = "3.5.1";

  family = "Inconsolata";
  hash = "sha256-vhkDsAFtOY49xbJYFEOLjQ+kTKngrF2XdRMPQGNF1YY=";
  license = lib.licenses.ofl;
}
