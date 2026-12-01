{
  lib,
  stdenv,
  fetchFromGitHub,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "bootterm";
  version = "0.6";

  src = fetchFromGitHub {
    owner = "wtarreau";
    repo = "bootterm";
    tag = "v${finalAttrs.version}";
    hash = "sha256-26kqP/iL0jFrtBLoerDTYbWMxU2xkGA8RRPwj6G++zY=";
  };

  makeFlags = [ "PREFIX=$(out)" ];

  meta = {
    description = "Simple, reliable and powerful terminal to ease connection to serial ports";
    homepage = "https://github.com/wtarreau/bootterm";
    license = lib.licenses.mit;
    mainProgram = "bt";
    platforms = lib.platforms.unix;
  };
})
