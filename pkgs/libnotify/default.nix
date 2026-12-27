{
  lib,
  stdenv,
  fetchurl,
  meson,
  ninja,
  pkg-config,
  libxslt,
  docbook-xsl-ns,
  glib,
  gdk-pixbuf,
}:

stdenv.mkDerivation rec {
  pname = "libnotify";
  version = "0.8.9";

  outputs = [
    "out"
    "man"
    "dev"
  ];

  src = fetchurl {
    url = "mirror://gnome/sources/${pname}/${lib.versions.majorMinor version}/${pname}-${version}.tar.xz";
    hash = "sha256-yQa7CEAn6lEvlKYPv8DMjU8X5LTVJb7TcNB6bYcUySM=";
  };

  mesonEntries = {
    tests = false;
    gtk_doc = false;
  };

  mesonFeatures = {
    docbook_docs = false;
    introspection = false;
  };

  strictDeps = true;

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    ninja
    pkg-config
    libxslt
    docbook-xsl-ns
    glib
  ];

  propagatedBuildInputs = [
    gdk-pixbuf
    glib
  ];

  meta = {
    description = "Library that sends desktop notifications to a notification daemon";
    homepage = "https://gitlab.gnome.org/GNOME/libnotify";
    license = lib.licenses.lgpl21;
    mainProgram = "notify-send";
    platforms = lib.platforms.unix;
  };
}
