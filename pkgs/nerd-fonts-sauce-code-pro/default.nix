{
  lib,
  buildNerdFont,
}:

buildNerdFont {
  pname = "nerd-fonts-sauce-code-pro";
  version = "3.5.1";

  family = "Source Code Pro";
  hash = "sha256-UOrXu3rdzifPS1X0//tmm18Ymf7OZ1+tYjoqdaR4yMc=";
  license = lib.licenses.ofl;
}
