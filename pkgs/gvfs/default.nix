{
  stdenv,
  lib,
  fetchurl,
  meson,
  ninja,
  pkg-config,
  replaceVars,
  gettext,
  dbus,
  glib,
  udevSupport ? stdenv.hostPlatform.isLinux,
  libgudev,
  udisks2Support ? false,
  udisks,
  libgcrypt,
  libcap,
  polkit,
  libgphoto2,
  avahi,
  libarchive,
  fuse,
  libcdio,
  libxml2,
  libsoup_3,
  libxslt,
  docbook_xsl,
  docbook-xml-dtd,
  samba,
  libmtp,
  gnomeSupport ? false,
  gtk3,
  libimobiledevice,
  libbluray,
  libcdio-paranoia,
  libnfs,
  openssh,
  libsecret ? null,
  python3,
  gsettings-desktop-schemas,
  # tinysparql is null - disable tracker support
}:

assert lib.assertMsg (!udisks2Support || udevSupport) "gvfs: UDisks2 support requires udev support";

stdenv.mkDerivation (finalAttrs: {
  pname = "gvfs";
  version = "1.62.0";

  src = fetchurl {
    url = "mirror://gnome/sources/gvfs/${lib.versions.majorMinor finalAttrs.version}/gvfs-${finalAttrs.version}.tar.xz";
    hash = "sha256-3Y5sJV/TvtXusZC1kCfIizjmPBvgky3c6c/rSPPEPQ8=";
  };

  patches = [
    (replaceVars ./hardcode-ssh-path.patch {
      ssh_program = "${lib.getBin openssh}/bin/ssh";
    })
  ];

  postPatch = ''
    patchShebangs test
  '';

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    ninja
    python3
    pkg-config
    gettext
    gtk3.wrapGAppsHook
    libxslt
    docbook_xsl
    docbook-xml-dtd.v4_2
  ];

  buildInputs = [
    glib
    libgcrypt
    dbus
    libgphoto2
    avahi
    libarchive
    libimobiledevice
    libbluray
    libnfs
    libxml2
    gsettings-desktop-schemas
    libsoup_3
  ]
  ++ lib.optionals udevSupport ([
    libgudev
    fuse
    libcdio
    samba
    libmtp
    libcap
    polkit
    libcdio-paranoia
  ])
  ++ lib.optional udisks2Support udisks;

  mesonEntries = {
    systemduserunitdir = "${placeholder "out"}/lib/systemd/user";
    tmpfilesdir = "no";
    udisks2 = udisks2Support;
    gcr = false;
    goa = false;
    keyring = false;
    onedrive = false;
  };

  mesonFlags = [
  ]
  ++ lib.optionals (!udevSupport) [
    "-Dgudev=false"
    "-Dfuse=false"
    "-Dcdda=false"
    "-Dsmb=false"
    "-Dmtp=false"
    "-Dadmin=false"
    "-Dgphoto2=false"
    "-Dlibusb=false"
    "-Dlogind=false"
  ]
  ++ lib.optionals (avahi == null) [
    "-Ddnssd=false"
  ]
  ++ lib.optionals (samba == null) [
    "-Dsmb=false"
  ];

  doInstallCheck = finalAttrs.finalPackage.doCheck;

  separateDebugInfo = true;

  meta = {
    description = "Virtual Filesystem support library";
    license = lib.licenses.lgpl2Plus;
    platforms = lib.platforms.unix;
  };
})
