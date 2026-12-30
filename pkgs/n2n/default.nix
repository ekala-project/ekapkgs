{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  libcap,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "n2n";
  version = "3.1.0";

  # nixpkgs-update: no auto update

  src = fetchFromGitHub {
    owner = "ntop";
    repo = "n2n";
    tag = finalAttrs.version;
    hash = "sha256-dYeKbO9+DzenuGqWLpFJ+FyjRsGIGl8Euj3TsR82D8A=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    libcap
  ];

  postPatch = ''
    patchShebangs autogen.sh
  '';

  preAutoreconf = ''
    ./autogen.sh
  '';

  env.PREFIX = placeholder "out";

  meta = {
    description = "Peer-to-peer VPN";
    homepage = "https://www.ntop.org/products/n2n/";
    license = lib.licenses.gpl3Plus;
  };
})
