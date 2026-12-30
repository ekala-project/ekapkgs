{
  lib,
  stdenv,
  replaceVars,
  fetchFromGitHub,
  fetchpatch,
  meson,
  ninja,
  pkg-config,
  cmake,
  gettext,
  xmlto,
  docbook-xsl-nons,
  docbook-xml-dtd,
  libxslt,
  libstemmer,
  glib,
  xapian,
  libxml2,
  libxmlb,
  libyaml,
  gobject-introspection,
  itstool,
  gperf,
  vala,
  curl,
  cairo,
  gdk-pixbuf,
  pango,
  librsvg,
  systemd,
  buildPackages,
  withIntrospection ?
    lib.meta.availableOn stdenv.hostPlatform gobject-introspection
    && stdenv.hostPlatform.emulatorAvailable buildPackages,
  withSystemd ? lib.meta.availableOn stdenv.hostPlatform systemd,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "appstream";
  version = "1.0.4";

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "ximion";
    repo = "appstream";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-UnSJcXH0yWK/dPKgbOx9x3iJjKcKNYFkD2Qs5c3FtM8=";
  };

  patches = [
    (replaceVars ./fix-paths.patch {
      libstemmer_includedir = "${lib.getDev libstemmer}/include";
    })

    (fetchpatch {
      name = "static.patch";
      url = "https://github.com/ximion/appstream/commit/90675d8853188f65897d2453346cb0acd531b58f.patch";
      hash = "sha256-d3h5h7B/MP3Sun5YwYCqMHcw4PMMwg1YS/S9vsMzkQ4=";
    })
  ];

  # fontconfig 2.18 no longer exposes FcFreeTypeQuery via fontconfig.h
  postPatch = ''
    substituteInPlace compose/asc-font.c \
      --replace-fail '#include <fontconfig/fontconfig.h>' \
        '#include <fontconfig/fontconfig.h>
    #include <fontconfig/fcfreetype.h>'
  '';

  strictDeps = true;

  depsBuildBuild = [
    pkg-config
  ];

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    ninja
    pkg-config
    cmake
    gettext
    libxslt
    xmlto
    docbook-xsl-nons
    docbook-xml-dtd.v4_5
    glib
    itstool
    gperf
  ]
  ++ lib.optionals withIntrospection [
    gobject-introspection
    vala
  ];

  buildInputs = [
    libstemmer
    glib
    xapian
    libxml2
    libxmlb
    libyaml
    curl
    cairo
    gdk-pixbuf
    pango
    librsvg
  ]
  ++ lib.optionals withSystemd [
    systemd
  ];

  mesonEntries = {
    apidocs = false;
    c_args = "-Wno-error=missing-include-dirs";
    docs = false;
    vapi = true;
    compose = true;
    gir = withIntrospection;
  };

  mesonFlags = lib.optionals (!withSystemd) [
    "-Dsystemd=false"
  ];

  meta = {
    description = "Software metadata handling library";
    homepage = "https://www.freedesktop.org/wiki/Distributions/AppStream/";
    license = lib.licenses.lgpl21Plus;
    mainProgram = "appstreamcli";
    platforms = lib.platforms.unix;
  };
})
