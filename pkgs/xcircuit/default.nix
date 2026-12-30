{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  automake,
  pkg-config,
  cairo,
  ghostscript,
  ngspice,
  tcl,
  tk,
  libxt,
  libxpm,
  libx11,
  libsm,
  libice,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "3.10.52";
  pname = "xcircuit";

  src = fetchFromGitHub {
    owner = "RTimothyEdwards";
    repo = "XCircuit";
    rev = "${finalAttrs.version}";
    sha256 = "sha256-vlydbyiECWHAYPKeGNHAp+G1Ov2wDh7VjAoio56Lr2I=";
  };

  nativeBuildInputs = [
    autoreconfHook
    automake
    pkg-config
  ];

  hardeningDisable = [ "format" ];

  configureFlags = [
    "--with-tcl=${tcl}/lib"
    "--with-tk=${tk}/lib"
    "--with-ngspice=${lib.getBin ngspice}/bin/ngspice"
  ];

  buildInputs = [
    cairo
    ghostscript
    libsm
    libxt
    libice
    libx11
    libxpm
    tcl
    tk
    zlib
  ];

  meta = {
    description = "Generic drawing program tailored to circuit diagrams";
    mainProgram = "xcircuit";
    homepage = "http://opencircuitdesign.com/xcircuit";
    license = lib.licenses.gpl2;
    platforms = lib.platforms.linux;
  };
})
