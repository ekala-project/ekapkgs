{
  stdenv,
  lib,
  fetchFromGitHub,
  cmake,
  pkg-config,
  pcre2,
  xxhash,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libyang";
  version = "6.5.2";

  src = fetchFromGitHub {
    owner = "CESNET";
    repo = "libyang";
    tag = "v${finalAttrs.version}";
    hash = "sha256-mqDXfMvP7B3rM1YvxO2zp01j3VX/oeWC1KRa8bCE/xM=";
  };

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
    xxhash
  ];

  propagatedBuildInputs = [
    pcre2
  ];

  cmakeEntries = {
    CMAKE_INSTALL_LIBDIR = "lib";
    CMAKE_INSTALL_INCLUDEDIR = "include";
  };

  meta = {
    description = "YANG data modelling language parser and toolkit";
    homepage = "https://github.com/CESNET/libyang";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
  };
})
