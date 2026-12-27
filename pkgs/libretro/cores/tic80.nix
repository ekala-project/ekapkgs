{
  lib,
  cmake,
  fetchFromGitHub,
  mkLibretroCore,
  pkg-config,
}:
mkLibretroCore {
  core = "tic80";
  version = "0-unstable-2026-09-03";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "tic-80";
    rev = "14fd99edc29962778bc88d81773288ffc6e8aa53";
    hash = "sha256-d1wTgIvnqWdlNnrwd5dw9Xy+6PVvyMOTV8AHEDdJAmc=";
    fetchSubmodules = true;
  };

  extraNativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
  ];

  makefile = "Makefile";

  # https://github.com/libretro/tic-80/blob/14fd99edc29962778bc88d81773288ffc6e8aa53/.gitlab-ci.yml#L12-L38
  cmakeEntries = {
    BUILD_LIBRETRO = true;
    BUILD_DEMO_CARTS = false;
    BUILD_EDITORS = false;
    BUILD_PRO = false;
    BUILD_PLAYER = false;
    BUILD_SDL = false;
    BUILD_SOKOL = false;
    BUILD_TOOLS = false;
    BUILD_TOUCH_INPUT = false;
    # Link the script languages into the core; otherwise they are built as
    # plugins the libretro core never loads, and running a cart segfaults
    BUILD_STATIC = true;
    BUILD_WITH_ALL = false;
    BUILD_WITH_LUA = true;
    BUILD_WITH_MOON = true;
    BUILD_WITH_FENNEL = true;
    BUILD_WITH_WREN = true;
    BUILD_WITH_WASM = true;
    BUILD_WITH_SQUIRREL = true;
    BUILD_WITH_PYTHON = true;
    BUILD_WITH_JS = true;
    BUILD_WITH_JANET = false;
    BUILD_WITH_RUBY = false;
    BUILD_WITH_YUE = false;
    BUILD_WITH_SCHEME = false;
    CMAKE_POLICY_VERSION_MINIMUM = "3.5";
  };

  preConfigure = "cd core";

  postBuild = "cd bin";

  meta = {
    description = "Port of TIC-80 to libretro";
    homepage = "https://github.com/libretro/tic-80";
    license = lib.licenses.mit;
  };
}
