{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cyclonedds";
  version = "11.1.1";

  src = fetchFromGitHub {
    owner = "eclipse-cyclonedds";
    repo = "cyclonedds";
    tag = finalAttrs.version;
    sha256 = "sha256-oZdrjAY0JK6xKgoKtZD1z4mrWy0EnFFxJSIpGIpyfYE=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  meta = {
    description = "Eclipse Cyclone DDS project";
    homepage = "https://cyclonedds.io/";
    license = lib.licenses.epl20;
  };
})
