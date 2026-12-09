# Tested with simple dump and restore -i, but complains that
# /nix/store/.../etc/dumpdates doesn't exist.

{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  e2fsprogs,
  ncurses,
  readline,
  util-linux,
  zlib,
  bzip2,
  lzo,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "dump";
  version = "0.4b56";

  src = fetchurl {
    url = "mirror://sourceforge/dump/dump-${finalAttrs.version}.tar.gz";
    hash = "sha256-BJp6WzZQrGhcdjxSN65K1LZA1OHi3/ldxIenmI6Nlqw=";
  };

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [
    e2fsprogs
    ncurses
    readline
    util-linux
    zlib
    bzip2
    lzo
  ];

  meta = {
    homepage = "https://dump.sourceforge.io/";
    description = "Linux Ext2 filesystem dump/restore utilities";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
  };
})
