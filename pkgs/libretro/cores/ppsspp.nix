{
  lib,
  cmake,
  fetchFromGitHub,
  libGL,
  libGLU,
  libzip,
  mkLibretroCore,
  pkg-config,
  python3,
  snappy,
  libx11,
}:
mkLibretroCore {
  core = "ppsspp";
  version = "0-unstable-2026-11-30";

  src = fetchFromGitHub {
    owner = "hrydgard";
    repo = "ppsspp";
    rev = "9e430c9729d2c0db6aeb0563d662a6f2c5a7a209";
    hash = "sha256-esHw345Pyf7qKPbEmL8iwU8RFVQvpCJuBxmc4KRO17Y=";
    fetchSubmodules = true;
  };

  extraNativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
    python3
  ];
  extraBuildInputs = [
    libGLU
    libGL
    libzip
    snappy
    libx11
  ];
  makefile = "Makefile";
  cmakeEntries = {
    LIBRETRO = true;
    # USE_SYSTEM_FFMPEG=ON causes several glitches during video playback
    # See: https://github.com/NixOS/nixpkgs/issues/304616
    USE_SYSTEM_FFMPEG = false;
    USE_SYSTEM_SNAPPY = true;
    USE_SYSTEM_LIBZIP = true;
    OpenGL_GL_PREFERENCE = "GLVND";
  };
  postBuild = "cd lib";

  meta = {
    description = "PPSSPP libretro port";
    homepage = "https://github.com/hrydgard/ppsspp";
    license = lib.licenses.gpl2Plus;
  };
}
