{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  sqlite,
  libtiff,
  curl,
  nlohmann_json,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "proj";
  version = "9.9.1";

  src = fetchFromGitHub {
    owner = "OSGeo";
    repo = "PROJ";
    tag = finalAttrs.version;
    hash = "sha256-BQz6oJtmtJ2r2GQCutK/OZgeOqeQHDslmWgnDHHHCaY=";
  };

  patches = [
    ./only-add-curl-for-static-builds.patch
  ];

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
  ];

  buildInputs = [
    sqlite
    libtiff
    curl
    nlohmann_json
  ];

  cmakeEntries = {
    NLOHMANN_JSON_ORIGIN = "external";
    EXE_SQLITE3 = "${sqlite}/bin/sqlite3";
    BUILD_TESTING = false;
  };

  env.CXXFLAGS = toString [
    "-include"
    "cstdint"
  ];

  meta = {
    description = "Cartographic Projections Library";
    homepage = "https://proj.org/";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
})
