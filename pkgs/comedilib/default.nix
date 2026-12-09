{
  stdenv,
  lib,
  fetchFromGitHub,
  autoreconfHook,
  flex,
  bison,
  xmlto,
  docbook_xsl,
  docbook-xml-dtd,
  swig,
  perl,
  python3,
  udevCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "comedilib";
  version = "0.13.0";

  src = fetchFromGitHub {
    owner = "Linux-Comedi";
    repo = "comedilib";
    tag = "r${lib.replaceStrings [ "." ] [ "_" ] finalAttrs.version}";
    hash = "sha256-EdzAcZf9ZkIxdZjhEcfDGFzCacjlQjrOpOZHlspMDe4=";
  };

  nativeBuildInputs = [
    autoreconfHook
    flex
    bison
    swig
    xmlto
    docbook-xml-dtd.v4_4
    docbook_xsl
    python3
    perl
    udevCheckHook
  ];

  # PDF generation is disabled without dblatex, but install-pdf-local still
  # tries to install the missing pdf/comedilib.pdf
  postPatch = ''
    substituteInPlace doc/Makefile.am \
      --replace-fail 'install_pdf = install-pdf-local' 'install_pdf ='
  '';

  preConfigure = ''
    patchShebangs --build doc/mkref doc/mkdr perl/Comedi.pm
  '';

  configureFlags = [
    "--with-udev-hotplug=${placeholder "out"}/lib"
    "--sysconfdir=${placeholder "out"}/etc"
  ];

  outputs = [
    "out"
    "dev"
    "man"
    "doc"
  ];

  meta = {
    description = "Linux Control and Measurement Device Interface Library";
    homepage = "https://github.com/Linux-Comedi/comedilib";
    license = lib.licenses.lgpl21;
    platforms = lib.platforms.linux;
  };
})
