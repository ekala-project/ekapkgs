{
  lib,
  buildNerdFont,
}:

buildNerdFont {
  pname = "nerd-fonts-ubuntu-mono";
  version = "3.5.1";

  family = "Ubuntu Mono";
  hash = "sha256-nE0Y4j4f+AmEn6Cv7Hmt5nxY4iFQyV6jc9IlmMHd6hg=";
  license = lib.licenses.ufl;
}
