{
  lib,
  buildNerdFont,
}:

buildNerdFont {
  pname = "nerd-fonts-liberation";
  version = "3.5.1";

  family = "Liberation Mono";
  hash = "sha256-EQbklvsG/cm/xHLFEZG1M2y1YlCVJZP4Bkhhlu+3GmY=";
  license = lib.licenses.ofl;
}
