{
  lib,
  stdenv,
  fetchFromGitHub,
  gtk3,
  cmake,
  gettext,
  pkg-config,
  libice,
  libsm,
  libxscrnsaver,
  libxtst,
  gobject-introspection,
  glib,
  glibmm_2_4,
  gtkmm3,
  at-spi2-core,
  pango,
  pangomm,
  cairo,
  cairomm_1_0,
  dbus,
  dbus-glib,
  gstreamer,
  libsigcxx_2_0,
  boost,
  fmt,
  spdlog,
  wayland,
  wayland-scanner,
  python3Packages,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "workrave";
  version = "1.11.6";

  src = fetchFromGitHub {
    repo = "workrave";
    owner = "rcaelers";
    rev = "v" + lib.concatStringsSep "_" (lib.splitVersion finalAttrs.version);
    hash = "sha256-7/snMwRo6Sje/Znl9RB/2gddcoSepU6O3KJAs29Iiy0=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    gettext
    pkg-config
    wayland-scanner
    gtk3.wrapGAppsHook
    python3Packages.jinja2
    gobject-introspection
  ];

  buildInputs = [
    libice
    libsm
    libxscrnsaver
    libxtst
    glib
    glibmm_2_4
    gtkmm3
    at-spi2-core
    pango
    pangomm
    cairo
    cairomm_1_0
    dbus
    dbus-glib
    gstreamer
    gstreamer.plugins-base
    gstreamer.plugins-good
    libsigcxx_2_0
    boost
    fmt
    spdlog
    wayland
  ];

  meta = {
    description = "Program to help prevent Repetitive Strain Injury";
    mainProgram = "workrave";
    homepage = "http://www.workrave.org/";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.linux;
  };
})
