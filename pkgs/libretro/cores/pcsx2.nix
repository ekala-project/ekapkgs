{
  lib,
  cmake,
  fetchFromGitHub,
  libGL,
  libGLU,
  mkLibretroCore,
  perl,
  pkg-config,
  xz,
}:
mkLibretroCore {
  core = "pcsx2";
  version = "0-unstable-2026-11-25";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "ps2";
    rev = "5dd6776695bfee261e931a5a3f9315c38f6b6431";
    hash = "sha256-fSau4x0rvaKDNbbBaXwYhBSZSG4Cc+hxZSQ4oWzo454=";
    fetchSubmodules = true;
  };

  extraNativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
    perl
  ];

  extraBuildInputs = [
    libGL
    libGLU
    xz
  ];

  cmakeEntries = {
    # Build bundled libraries with CMake 4.
    CMAKE_POLICY_VERSION_MINIMUM = "3.5";
    # Explicitly set ARCH_FLAG to avoid -march=native
    # https://github.com/libretro/ps2/blob/9485a53fa5aa2bff17e04518116107f81a8c82e3/cmake/BuildParameters.cmake#L106-L117
    ARCH_FLAG = "-msse4.1";
  };

  makefile = "Makefile";

  preInstall = "cd bin";

  meta = {
    description = "Port of PCSX2 to libretro";
    homepage = "https://github.com/libretro/ps2";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.x86;
  };
}
