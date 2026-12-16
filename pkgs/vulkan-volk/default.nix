{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  vulkan-headers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "volk";
  version = "1.4.370.0";

  src = fetchFromGitHub {
    owner = "zeux";
    repo = "volk";
    tag = "vulkan-sdk-${finalAttrs.version}";
    hash = "sha256-oZob3EsWOBfYx7HpBt4JAqqFRUGrgloCGzPzvtatygE=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  buildInputs = [ vulkan-headers ];

  cmakeEntries = {
    VOLK_INSTALL = true;
  };

  meta = {
    description = "Meta loader for Vulkan API";
    homepage = "https://github.com/zeux/volk";
    platforms = lib.platforms.all;
    license = lib.licenses.mit;
  };
})
