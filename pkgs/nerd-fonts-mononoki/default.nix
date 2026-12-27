{
  lib,
  buildNerdFont,
}:

buildNerdFont {
  pname = "nerd-fonts-mononoki";
  version = "3.5.1";

  family = "Mononoki";
  hash = "sha256-hM+Wv4FkX5frEaQQ5v662GR4SgolS7pKNI1v+WZaARQ=";
  license = lib.licenses.ofl;
}
