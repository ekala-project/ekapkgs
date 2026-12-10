{
  autoreconfHook,
  fetchFromGitHub,
  gensio,
  lib,
  libxcrypt,
  libyaml,
  pkg-config,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ser2net";
  version = "4.6.11";

  src = fetchFromGitHub {
    owner = "cminyard";
    repo = "ser2net";
    tag = "v${finalAttrs.version}";
    hash = "sha256-q7uhQbmirsB5JyvxZTG3QG1J9zypNwCH+RRtrGD9M3o=";
  };

  nativeBuildInputs = [
    pkg-config
    autoreconfHook
  ];

  buildInputs = [
    gensio
    libxcrypt
    libyaml
  ];

  meta = {
    description = "Serial to network connection server";
    homepage = "https://github.com/cminyard/ser2net";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
    mainProgram = "ser2net";
  };
})
