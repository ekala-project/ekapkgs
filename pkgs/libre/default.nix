{
  lib,
  stdenv,
  fetchFromGitHub,
  zlib,
  openssl,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "4.14.0";
  pname = "libre";

  src = fetchFromGitHub {
    owner = "baresip";
    repo = "re";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-OuX3ljB20egd2N0yED2nFTjKXRAsmDeFtlfEtqmlzHw=";
  };

  buildInputs = [
    openssl
    zlib
  ];

  nativeBuildInputs = [
    cmake.configurePhaseHook
    cmake
  ];

  cmakeEntries = {
    CMAKE_INSTALL_LIBDIR = "lib";
    CMAKE_INSTALL_INCLUDEDIR = "include";
  };

  meta = {
    description = "Library for real-time communications with async IO support and a complete SIP stack";
    homepage = "https://github.com/baresip/re";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
  };
})
