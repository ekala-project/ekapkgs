{
  lib,
  fetchFromGitHub,
  cmake,
  curl,
  glslang,
  libevdev,
  libGL,
  libGLU,
  libx11,
  libxcb,
  libxcb-util,
  libxext,
  libxi,
  libxinerama,
  libxrandr,
  mkLibretroCore,
  pkg-config,
  udev,
}:
mkLibretroCore {
  core = "dolphin";
  version = "0-unstable-2026-11-25";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "dolphin";
    rev = "a91b1d311d4d57757282e0644a63bfd100d8d232";
    hash = "sha256-Y18IQFx8eh1PoFznbHbO7qVnMKIMsRMqBAAh9CObMp0=";
    fetchSubmodules = true;
  };

  extraNativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    curl
    pkg-config
  ];

  extraBuildInputs = [
    glslang
    libGL
    libGLU
    libevdev
    libx11
    libxcb
    libxcb-util
    libxext
    libxi
    libxinerama
    libxrandr
    udev
  ];

  makefile = "Makefile";

  cmakeEntries = {
    ENABLE_LTO = true;
    ENABLE_NOGUI = false;
    ENABLE_QT = false;
    ENABLE_TESTS = false;
    LIBRETRO = true;
    USE_SHARED_ENET = false;
    CMAKE_POLICY_VERSION_MINIMUM = "3.5";
  };

  meta = {
    description = "Port of Dolphin to libretro";
    homepage = "https://github.com/libretro/dolphin";
    license = lib.licenses.gpl2Plus;
  };
}
