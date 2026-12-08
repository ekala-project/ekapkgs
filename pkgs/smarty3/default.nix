{
  lib,
  stdenv,
  fetchFromGitHub,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "smarty3";
  version = "5.9.1";

  src = fetchFromGitHub {
    owner = "smarty-php";
    repo = "smarty";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EP5VNNS5XhYLN3l0JesMxKLV/kVPF8a+3NMMDR3xrCo=";
  };

  installPhase = ''
    mkdir $out
    cp -r libs/* $out
  '';

  meta = {
    description = "Smarty 3 template engine";
    longDescription = ''
      Smarty is a template engine for PHP, facilitating the
      separation of presentation (HTML/CSS) from application
      logic. This implies that PHP code is application
      logic, and is separated from the presentation.
    '';
    homepage = "https://www.smarty.net";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.unix;
  };
})
