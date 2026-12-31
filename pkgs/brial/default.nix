{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  boost,
  m4ri,
  gd,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "1.2.16";
  pname = "brial";

  src = fetchFromGitHub {
    owner = "BRiAl";
    repo = "BRiAl";
    tag = finalAttrs.version;
    sha256 = "sha256-MBIT3exjWp4gXnCsoG5oLuvoXhqSCmHMnfB2riit4FI=";
  };

  # FIXME package boost-test and enable checks

  configureFlags = [
    "--with-boost-unit-test-framework=no"
  ];

  buildInputs = [
    boost
    m4ri
    gd
  ];

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  meta = {
    homepage = "https://github.com/BRiAl/BRiAl";
    description = "Legacy version of PolyBoRi maintained by sagemath developers";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.unix;
  };
})
