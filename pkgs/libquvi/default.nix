{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  curl,
  lua,
  libquvi-scripts,
  libproxy,
  glib,
  libgcrypt,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libquvi";
  version = "0.9.4";

  src = fetchurl {
    url = "mirror://sourceforge/quvi/libquvi-${finalAttrs.version}.tar.xz";
    hash = "sha256-LT/iiVSmjtl1h+e5IK2lCVxFAQXpk86t6FYG2t+agbI=";
  };

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    curl
    lua.v5_1
    libquvi-scripts
    libproxy
    glib
    libgcrypt
  ];

  # AM_PATH_LIBGCRYPT looks up libgcrypt-config on PATH
  configureFlags = [ "LIBGCRYPT_CONFIG=${lib.getDev libgcrypt}/bin/libgcrypt-config" ];

  meta = {
    description = "Library for parsing video download links";
    homepage = "https://quvi.sourceforge.net/";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.unix;
  };
})
