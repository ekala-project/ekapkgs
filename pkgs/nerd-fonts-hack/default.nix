{
  lib,
  buildNerdFont,
}:

buildNerdFont {
  pname = "nerd-fonts-hack";
  version = "3.5.1";

  family = "Hack";
  hash = "sha256-zdOJRy4Q4iYVIBQP8bOCtPiiJq9f0LJzW5ddMRUdnDw=";
  license = lib.licenses.bitstreamVera;
}
