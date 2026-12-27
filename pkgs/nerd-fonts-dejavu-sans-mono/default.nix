{
  lib,
  buildNerdFont,
}:

buildNerdFont {
  pname = "nerd-fonts-dejavu-sans-mono";
  version = "3.5.1";

  family = "DejaVu Sans Mono";
  hash = "sha256-nT8tYPqnkLEBkDwphLicETl/xjuc5D8tzSX/7U+0Tl8=";
  license = lib.licenses.bitstreamVera;
}
