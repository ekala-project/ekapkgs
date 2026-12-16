{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  extra-cmake-modules,
  fcitx5,
  gobject-introspection,
  glib,
  gtk2,
  gtk3,
  gtk4,
  fmt,
  libuuid,
  libselinux,
  libsepol,
  libthai,
  libdatrie,
  libxdmcp,
  libxkbcommon,
  libepoxy,
  dbus,
  at-spi2-core,
  libxtst,
  withGTK2 ? false,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fcitx5-gtk";
  version = "5.1.8";

  src = fetchFromGitHub {
    owner = "fcitx";
    repo = "fcitx5-gtk";
    tag = finalAttrs.version;
    hash = "sha256-lgTP+Gq1Qkb5ZIFPenn0isAcqOY6pKidC+J5eTd9YkY=";
  };

  outputs = [
    "out"
    "dev"
  ];

  cmakeEntries = {
    GOBJECT_INTROSPECTION_GIRDIR = "share/gir-1.0";
    GOBJECT_INTROSPECTION_TYPELIBDIR = "lib/girepository-1.0";
    ENABLE_GTK2_IM_MODULE = withGTK2;
  };

  buildInputs = [
    extra-cmake-modules
    glib
    gtk3
    gtk4
    fmt
    fcitx5
    libuuid
    libselinux
    libsepol
    libthai
    libdatrie
    libxdmcp
    libxkbcommon
    libepoxy
    dbus
    at-spi2-core
    libxtst
  ]
  ++ lib.optional withGTK2 gtk2;

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
    gobject-introspection
  ];

  meta = {
    description = "Fcitx5 gtk im module and glib based dbus client library";
    homepage = "https://github.com/fcitx/fcitx5-gtk";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.linux;
  };
})
