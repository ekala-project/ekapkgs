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
  version = "4.6.12";

  src = fetchFromGitHub {
    owner = "cminyard";
    repo = "ser2net";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9k7Ci3zNRjE8b1L34iPlt/7cAALgRf3Rp5H1C0NwEIg=";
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
