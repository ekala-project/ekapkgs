{
  autoreconfHook,
  fetchFromGitHub,
  lib,
  pkg-config,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gensio";
  version = "3.0.6";

  src = fetchFromGitHub {
    owner = "cminyard";
    repo = "gensio";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-k6YAQDrGwmZoq0bx+WzXHMPh/1Zi8JQ9bTDxyJLcIJA=";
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
