{
  lib,
  stdenv,
  fetchurl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libquvi-scripts";
  version = "0.9.20131130";

  # The release tarball ships the VERSION file and pre-built man page that the
  # git tree lacks (the latter otherwise requires asciidoc's a2x).
  src = fetchurl {
    url = "mirror://sourceforge/quvi/libquvi-scripts-${finalAttrs.version}.tar.xz";
    hash = "sha256-F/Ifn6wQz2CvJ0HyyGqP/YAHqjNNHreP9uzhMMs3d+M=";
  };

  meta = {
    description = "Scripts for libquvi, a library for parsing video download links";
    homepage = "https://github.com/guendto/libquvi-scripts";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.unix;
  };
})
