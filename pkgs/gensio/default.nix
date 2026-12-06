{
  autoreconfHook,
  fetchFromGitHub,
  lib,
  pkg-config,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gensio";
  version = "3.0.5";

  src = fetchFromGitHub {
    owner = "cminyard";
    repo = "gensio";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-UCbdppquGXTpRRlMZ+botSd1OZ+ztqudV8Bd/7Lk51I=";
  };

  configureFlags = [
    "--with-python=no"
  ];

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  meta = {
    description = "General Stream I/O";
    homepage = "https://sourceforge.net/projects/ser2net/";
    license = lib.licenses.gpl2;
    mainProgram = "gensiot";
    platforms = lib.platforms.unix;
  };
})
