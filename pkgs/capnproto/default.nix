{
  lib,
  pkg-config,
  clangStdenv,
  fetchFromGitHub,
  cmake,
  openssl,
  zlib,
}:

clangStdenv.mkDerivation rec {
  pname = "capnproto";
  version = "1.6.1";

  src = fetchFromGitHub {
    owner = "capnproto";
    repo = "capnproto";
    tag = "v${version}";
    hash = "sha256-Vx/Kbv9koXPucHDmbcio8U67SMh2X6hpB//fx5OPmWY=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
  ];

  propagatedBuildInputs = [
    openssl
    zlib
  ];

  cmakeEntries = {
    BUILD_SHARED_LIBS = true;
    WITH_FIBERS = false;
    CMAKE_BUILD_TYPE = "None";
  };

  env = {
    CXXFLAGS = "-std=c++20";
  };

  meta = {
    homepage = "https://capnproto.org/";
    description = "Cap'n Proto cerealization protocol";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
  };
}
