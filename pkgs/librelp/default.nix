{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  gnutls,
  openssl,
  pkg-config,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "librelp";
  version = "2.0.2";

  src = fetchFromGitHub {
    owner = "rsyslog";
    repo = "librelp";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-OAc0h5QP6iI3c3T3+WGnT9Cu8dijkSfkl/HDllvpT7M=";
  };

  nativeBuildInputs = [
    pkg-config
    autoreconfHook
  ];

  buildInputs = [
    gnutls
    zlib
    openssl
  ];

  meta = {
    description = "Reliable logging library";
    homepage = "https://www.librelp.com/";
    license = lib.licenses.gpl2;
    platforms = lib.platforms.linux;
  };
})
