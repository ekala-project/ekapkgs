{
  lib,
  stdenv,
  fetchurl,
  pkg-config,
  intltool,
  python3Packages,
  glib,
  libxml2,
  libxslt,
  sqlite,
  libsoup_3,
  webkitgtk,
  json-glib,
  gstreamer,
  libnotify,
  gtk3,
  gsettings-desktop-schemas,
  libpeas2,
  libsecret,
  glib-networking,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "liferea";
  version = "1.16.16";

  src = fetchurl {
    url = "https://github.com/lwindolf/liferea/releases/download/v${finalAttrs.version}/liferea-${finalAttrs.version}.tar.bz2";
    hash = "sha256-6NBIvKsWxRZnB1lRzTyvxItOcXfSOltCo1NRz4oCjVk=";
  };

  nativeBuildInputs = [
    gtk3.wrapGAppsHook
    python3Packages.wrapPython
    intltool
    pkg-config
  ];

  configureFlags = [
    "--disable-introspection"
  ];

  buildInputs = [
    glib
    gtk3
    (webkitgtk.gtk3.override { enableGeoLocation = false; })
    libxml2
    libxslt
    sqlite
    libsoup_3
    libpeas2
    gsettings-desktop-schemas
    json-glib
    libsecret
    glib-networking
    libnotify
    gstreamer
    gstreamer.plugins-base
    gstreamer.plugins-good
    gstreamer.plugins-bad
  ];

  postFixup = ''
    buildPythonPath ${python3Packages.pycairo}
    patchPythonScript $out/lib/liferea/plugins/trayicon.py

    buildPythonPath ${python3Packages.requests}
    patchPythonScript $out/lib/liferea/plugins/download-manager.py
  '';

  # 2.x is a GTK4 port needing libadwaita >= 1.9 (gtk4 >= 4.21); upstream
  # still maintains the GTK3 1.16 series
  passthru.ekapkgs-update.semver-strategy = "minor";

  meta = {
    description = "GTK-based news feed aggregator";
    homepage = "http://lzone.de/liferea/";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;

    longDescription = ''
      Liferea (Linux Feed Reader) is an RSS/RDF feed reader.
      It's intended to be a clone of the Windows-only FeedReader.
      It can be used to maintain a list of subscribed feeds,
      browse through their items, and show their contents.
    '';
  };
})
