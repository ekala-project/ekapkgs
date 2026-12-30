{
  lib,
  stdenv,
  fetchurl,
  tcl,
  openssl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "tcltls";
  version = "1.7.22";

  src = fetchurl {
    url = "https://core.tcl-lang.org/tcltls/uv/tcltls-${finalAttrs.version}.tar.gz";
    hash = "sha256-6E4reideyCxKqp0bH5eG2+Q1jIFekXU5/+f2Z/9Lw7Q=";
  };

  nativeBuildInputs = [ tcl ];

  buildInputs = [
    tcl
    openssl
  ];

  configureFlags = [
    "--with-tcl=${tcl}/lib"
    "--with-ssl-dir=${openssl.dev}"
  ];

  meta = {
    description = "TLS extension for Tcl";
    homepage = "https://core.tcl-lang.org/tcltls";
    license = lib.licenses.tcl;
    platforms = lib.platforms.unix;
  };
})
