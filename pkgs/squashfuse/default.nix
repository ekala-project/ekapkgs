{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  libtool,
  fuse,
  pkg-config,
  lz4,
  xz,
  zlib,
  lzo,
  zstd,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "squashfuse";
  version = "0.6.5";

  src = fetchFromGitHub {
    owner = "vasi";
    repo = "squashfuse";
    tag = finalAttrs.version;
    hash = "sha256-Uu2ixX+FHXuUvpghf9T00kaX+kOoe52TTEwMR5ckjWw=";
  };

  nativeBuildInputs = [
    autoreconfHook
    libtool
    pkg-config
  ];

  buildInputs = [
    lz4
    xz
    zlib
    lzo
    zstd
    fuse
  ];

  meta = {
    description = "FUSE filesystem to mount squashfs archives";
    homepage = "https://github.com/vasi/squashfuse";
    platforms = lib.platforms.unix;
    license = lib.licenses.bsd2;
  };
})
