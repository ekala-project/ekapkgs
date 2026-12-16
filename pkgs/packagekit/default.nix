{
  stdenv,
  fetchFromGitHub,
  lib,
  gettext,
  glib,
  pkg-config,
  polkit,
  python3,
  sqlite,
  gobject-introspection,
  vala,
  jansson,
  docbook_xsl_ns ? docbook-xsl-ns,
  docbook-xsl-ns ? null,
  gtk-doc,
  boost,
  meson,
  ninja,
  libxslt,
  docbook-xsl-nons,
  docbook-xml-dtd,
  libxml2,
  gstreamer,
  gtk3,
  enableSystemd ? true,
  systemd,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "packagekit";
  version = "1.4.1";

  outputs = [
    "out"
    "dev"
    "devdoc"
  ];

  src = fetchFromGitHub {
    owner = "PackageKit";
    repo = "PackageKit";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nuEp7O/HLvNflnTtrvmrW+evCk5/Zadf8ShbBOR6e5w=";
  };

  buildInputs = [
    glib
    polkit
    python3
    gstreamer
    gstreamer.plugins-base
    gtk3
    jansson
    sqlite
    boost
  ]
  ++ lib.optional enableSystemd systemd;

  nativeBuildInputs = [
    gobject-introspection
    glib
    vala
    gettext
    pkg-config
    gtk-doc
    meson
    meson.configurePhaseHook
    libxslt
    docbook-xsl-nons
    docbook-xml-dtd.v4_2
    libxml2
    ninja
    python3
  ];

  strictDeps = true;

  mesonEntries = {
    systemd = enableSystemd;
    dbus_sys = "${placeholder "out"}/share/dbus-1/system.d";
    dbus_services = "${placeholder "out"}/share/dbus-1/system-services";
    systemdsystemunitdir = "${placeholder "out"}/lib/systemd/system";
    cron = false;
    gtk_doc = true;
    bash_completion = false;
    bash_command_not_found = false;
  };

  mesonFlags = [
    "--sysconfdir=/etc"
    "--localstatedir=/var"
  ];

  postPatch = ''
    patchShebangs tests/runner
    substituteInPlace data/config/meson.build \
      --replace-fail "install_dir: join_paths(get_option('sysconfdir'), 'PackageKit')" "install_dir: join_paths('$out', 'etc', 'PackageKit')"
    substituteInPlace data/meson.build \
      --replace-fail "install_dir: join_paths(get_option('localstatedir'), 'lib', 'PackageKit')," "install_dir: join_paths('$out', 'var', 'lib', 'PackageKit'),"
  ''
  + lib.optionalString (docbook_xsl_ns != null) ''
    substituteInPlace client/meson.build \
      --replace-fail http://docbook.sourceforge.net/release/xsl-ns/current ${docbook_xsl_ns}/share/xml/docbook-xsl-ns
  '';

  meta = {
    description = "System to facilitate installing and updating packages";
    homepage = "https://github.com/PackageKit/PackageKit";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.unix;
  };
})
