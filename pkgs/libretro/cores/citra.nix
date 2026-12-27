{
  lib,
  cmake,
  fetchFromGitHub,
  libGL,
  libGLU,
  libx11,
  mkLibretroCore,
}:
mkLibretroCore {
  core = "citra";
  version = "0-unstable-2026-09-20";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "citra";
    rev = "a0483e9abe8134ae6b290cdca7d49cb77689f05b";
    hash = "sha256-o0B/y2gMhZE+29LUmnXubQ6BJBDlU7ItqsYbQhylEFA=";
    fetchSubmodules = true;
  };

  makefile = "Makefile";

  extraBuildInputs = [
    libGL
    libGLU
    libx11
  ];

  extraNativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  # https://github.com/libretro/citra/blob/a0483e9abe8134ae6b290cdca7d49cb77689f05b/.gitlab-ci.yml#L6
  cmakeEntries = {
    ENABLE_TESTS = false;
    ENABLE_DEDICATED_ROOM = false;
    ENABLE_SDL2 = false;
    ENABLE_QT = false;
    ENABLE_WEB_SERVICE = false;
    ENABLE_SCRIPTING = false;
    ENABLE_OPENAL = false;
    ENABLE_LIBUSB = false;
    CITRA_ENABLE_BUNDLE_TARGET = false;
    CITRA_WARNINGS_AS_ERRORS = false;
    # glslang's SPIR-V optimizer needs SPIRV-Tools, which is not vendored
    ENABLE_OPT = false;
    CMAKE_POLICY_VERSION_MINIMUM = "3.5";
  };

  meta = {
    description = "Port of Citra to libretro";
    homepage = "https://github.com/libretro/citra";
    license = lib.licenses.gpl2Plus;
  };
}
