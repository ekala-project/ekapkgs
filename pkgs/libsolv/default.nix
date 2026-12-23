{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  pkg-config,
  zlib,
  xz,
  bzip2,
  zchunk,
  zstd,
  expat,
  withRpm ? false,
  rpm ? null,
  db,
  withConda ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "0.7.42";
  pname = "libsolv";

  src = fetchFromGitHub {
    owner = "openSUSE";
    repo = "libsolv";
    tag = finalAttrs.version;
    hash = "sha256-uwQldDkP14uYAtMxd+oOgHpOzBUhiEXLshTZtqpnv5c=";
  };

  cmakeEntries = {
    ENABLE_COMPLEX_DEPS = true;
    ENABLE_CONDA = withConda;
    ENABLE_LZMA_COMPRESSION = true;
    ENABLE_BZIP2_COMPRESSION = true;
    ENABLE_ZSTD_COMPRESSION = true;
    ENABLE_ZCHUNK_COMPRESSION = true;
    WITH_SYSTEM_ZCHUNK = true;
  };

  cmakeFlags = lib.optionals withRpm [
    "-DENABLE_COMPS=true"
    "-DENABLE_PUBKEY=true"
    "-DENABLE_RPMDB=true"
    "-DENABLE_RPMDB_BYRPMHEADER=true"
    "-DENABLE_RPMMD=true"
  ];

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    ninja
    pkg-config
  ];

  buildInputs = [
    zlib
    xz
    bzip2
    zchunk
    zstd
    expat
    db
  ]
  ++ lib.optional withRpm rpm;

  meta = {
    description = "Free package dependency solver";
    homepage = "https://github.com/openSUSE/libsolv";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
  };
})
