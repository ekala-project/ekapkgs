{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "shine";
  version = "4.0.0";

  src = fetchFromGitHub {
    owner = "toots";
    repo = "shine";
    rev = "${finalAttrs.version}";
    hash = "sha256-DMj0Kj/qQduC313KPFGCahffTX0U9JZdqFgG628OBx8=";
  };

  nativeBuildInputs = [ autoreconfHook ];

  meta = {
    description = "Fast fixed-point mp3 encoding library";
    mainProgram = "shineenc";
    homepage = "https://github.com/toots/shine";
    license = lib.licenses.lgpl2Only;
    platforms = lib.platforms.unix;
  };
})
