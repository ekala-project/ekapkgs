{
  lib,
  fetchFromGitHub,
  stdenv,
  meson,
  ninja,
  pkg-config,
  appstream,
  desktop-file-utils,
  gettext,
  libxml2,
  shared-mime-info,
  gtk3,
  glib,
  libb2,
  libblake3,
  libgcrypt,
  librsvg,
  xxhash,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gtkhash";
  version = "2.0";

  src = fetchFromGitHub {
    repo = "gtkhash";
    owner = "gtkhash";
    tag = "v${finalAttrs.version}";
    hash = "sha256-QJ9tT0OcfVAge9fkM7gZO725lIRVN0TXL8rc7hMxAtc=";
  };

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    ninja
    pkg-config
    appstream
    desktop-file-utils # update-desktop-database
    gettext
    libxml2 # xmllint
    shared-mime-info # update-mime-database
    gtk3 # gtk-update-icon-cache
    gtk3.wrapGAppsHook
  ];

  buildInputs = [
    gtk3
    glib
    libb2
    libblake3
    libgcrypt
    librsvg
    xxhash
    zlib
  ];

  mesonEntries = {
    # LTO objects in the internal static libraries need an LTO-aware ar
    b_lto = false;
  };

  strictDeps = true;

  meta = {
    description = "Cross-platform desktop utility for computing message digests or checksums";
    homepage = "https://gtkhash.org";
    license = lib.licenses.gpl2Plus;
    mainProgram = "gtkhash";
    platforms = lib.platforms.unix;
  };
})
