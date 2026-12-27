{
  lib,
  buildNerdFont,
}:

buildNerdFont {
  pname = "nerd-fonts-roboto-mono";
  version = "3.5.1";

  family = "Roboto Mono";
  hash = "sha256-YfU0OLJAoAyHyS3Cw3LbC7smRHOzaoFE6mK6v3h/g4M=";
  license = lib.licenses.asl20;
}
