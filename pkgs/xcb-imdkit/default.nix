{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  extra-cmake-modules,
  uthash,
  libxcb-util,
  libxcb-keysyms,
  xorgproto,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xcb-imdkit";
  version = "1.0.11";

  src = fetchFromGitHub {
    owner = "fcitx";
    repo = "xcb-imdkit";
    tag = finalAttrs.version;
    hash = "sha256-yREbXFt+O1v4y3iYjhmecQWDWA/2UufjjwwaQoEUqZA=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    extra-cmake-modules
    xorgproto
    uthash
  ];

  buildInputs = [
    extra-cmake-modules
    libxcb-util
    libxcb-keysyms
  ];

  meta = {
    description = "Input method development support for xcb";
    homepage = "https://github.com/fcitx/xcb-imdkit";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.linux;
  };
})
