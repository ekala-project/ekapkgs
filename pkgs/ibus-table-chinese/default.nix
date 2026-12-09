{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  ibus,
  ibus-table,
  python3,
  cmake,
  writableTmpDirAsHomeHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ibus-table-chinese";
  version = "1.8.15";

  src = fetchFromGitHub {
    owner = "mike-fabian";
    repo = "ibus-table-chinese";
    tag = finalAttrs.version;
    hash = "sha256-DjAgtCnGxF8fS38xow9GHggUotoO8prpWKBNJo/a4aQ=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
    writableTmpDirAsHomeHook
    ibus-table
  ];

  buildInputs = [
    ibus
    python3
  ];

  meta = {
    isIbusEngine = true;
    description = "Chinese tables for IBus-Table";
    homepage = "https://github.com/mike-fabian/ibus-table-chinese";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.linux;
  };
})
