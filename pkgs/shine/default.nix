{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "shine";
  version = "4.0.1";

  src = fetchFromGitHub {
    owner = "toots";
    repo = "shine";
    rev = "v${finalAttrs.version}";
    hash = "sha256-j3ylAuscgaPYS7I5nLyy8t+HV5s5S4ZxTkqT24OXATY=";
  };

  nativeBuildInputs = [ autoreconfHook ];

  meta = {
    description = "Fast fixed-point mp3 encoding library";
    mainProgram = "shineenc";
    homepage = "https://github.com/toots/shine";
    license = lib.licenses.lgpl2Only;
  };
})
