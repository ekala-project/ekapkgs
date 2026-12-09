{
  lib,
  stdenv,
  fetchFromGitHub,
  autoconf,
  automake,
  mandoc,
  i2util,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "owamp";
  version = "5.2.6";

  src = fetchFromGitHub {
    owner = "perfsonar";
    repo = "owamp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fxhr6Q7e8O99GcNicwqeWatoLVYz2aVVF1eF5NZqqXs=";
  };

  sourceRoot = "${finalAttrs.src.name}/owamp/owamp";

  nativeBuildInputs = [
    autoconf
    automake
    # soelim, for the man pages
    mandoc
  ];

  buildInputs = [ i2util ];

  preConfigure = ''
    ./bootstrap
  '';

  meta = {
    homepage = "http://software.internet2.edu/owamp/";
    description = "Tool for performing one-way active measurements";
    platforms = lib.platforms.linux;
    license = lib.licenses.asl20;
  };
})
