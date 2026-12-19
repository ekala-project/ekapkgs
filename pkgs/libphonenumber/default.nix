{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  gtest,
  java,
  pkg-config,
  boost,
  icu,
  protobuf,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libphonenumber";
  version = "9.0.45";

  src = fetchFromGitHub {
    owner = "google";
    repo = "libphonenumber";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9jLhLTUMJPVHPh4vM8WmRfq6O7Yi2ENVKW+q4C9/prE=";
  };

  patches = [
    ./build-reproducibility.patch
  ];

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    java
    pkg-config
    protobuf
  ];

  buildInputs = [
    boost
    gtest
    icu
    protobuf
  ];

  cmakeDir = "../cpp";

  env.NIX_CFLAGS_COMPILE = "-Wno-error=deprecated-declarations";

  doCheck = true;

  checkTarget = "tests";

  meta = with lib; {
    description = "Google's i18n library for parsing and using phone numbers";
    homepage = "https://github.com/google/libphonenumber";
    license = licenses.asl20;
    platforms = lib.platforms.unix;
  };
})
