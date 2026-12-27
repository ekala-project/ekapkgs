{
  autoconf,
  autoconf-archive,
  automake,
  dbus,
  dbus-glib,
  docbook-xml-dtd,
  docbook-xsl-nons,
  fetchFromGitHub,
  glib,
  gtk-doc,
  libevdev,
  libtool,
  libxml2,
  pkg-config,
  lib,
  stdenv,
  upower,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "thermald";
  version = "2.5.12";

  outputs = [
    "out"
    "devdoc"
  ];

  src = fetchFromGitHub {
    owner = "intel";
    repo = "thermal_daemon";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-pppza3HVKl27K/dM4G5h9095N9Fw4a/7FZD95/2Llu8=";
  };

  nativeBuildInputs = [
    autoconf
    autoconf-archive
    automake
    docbook-xsl-nons
    docbook-xml-dtd.v4_1_2
    glib.dev
    gtk-doc
    libtool
    pkg-config
  ];

  buildInputs = [
    dbus
    dbus-glib
    gtk-doc
    libevdev
    libxml2
    upower
  ];

  configureFlags = [
    "--sysconfdir=${placeholder "out"}/etc"
    "--localstatedir=/var"
    "--enable-gtk-doc"
    "--with-dbus-sys-dir=${placeholder "out"}/share/dbus-1/system.d"
    "--with-systemdsystemunitdir=${placeholder "out"}/etc/systemd/system"
  ];

  preConfigure = "NO_CONFIGURE=1 ./autogen.sh";

  postInstall = ''
    cp ./data/thermal-conf.xml $out/etc/thermald/
  '';

  meta = {
    description = "Thermal Daemon";
    homepage = "https://github.com/intel/thermal_daemon";
    changelog = "https://github.com/intel/thermal_daemon/blob/master/README.txt";
    license = lib.licenses.gpl2Plus;
    platforms = [
      "x86_64-linux"
      "i686-linux"
    ];
    mainProgram = "thermald";
  };
})
