{
  lib,
  stdenv,
  fetchFromGitHub,
  autoconf-archive,
  autoreconfHook,
  pkg-config,
  gettext,
  itstool,
  libxml2,
  caja ? null,
  gtk3,
  hicolor-icon-theme,
  json-glib,
  mate-common,
  mate-desktop,
  yelp-tools,
  withMagic ? stdenv.buildPlatform.canExecute stdenv.hostPlatform,
  file,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "engrampa";
  version = "1.29.0";

  src = fetchFromGitHub {
    owner = "mate-desktop";
    repo = "engrampa";
    tag = "v${finalAttrs.version}";
    fetchSubmodules = true;
    hash = "sha256-LkdvH873e5C4n/QRuP1nUp/qX/mSJM0PzynoeJR/TbI=";
  };

  nativeBuildInputs = [
    autoconf-archive
    autoreconfHook
    pkg-config
    gettext
    itstool
    libxml2
    mate-common
    gtk3.wrapGAppsHook
    yelp-tools
  ];

  buildInputs = [
    gtk3
    hicolor-icon-theme
    json-glib
    mate-desktop
  ]
  ++ lib.optional (caja != null) caja
  ++ lib.optionals withMagic [
    file
  ];

  configureFlags =
    (
      if caja != null then
        [
          "--with-cajadir=$$out/lib/caja/extensions-2.0"
        ]
      else
        [
          "--disable-caja-actions"
        ]
    )
    ++ lib.optionals withMagic [
      "--enable-magic"
    ];

  meta = {
    description = "Archive Manager for MATE";
    mainProgram = "engrampa";
    homepage = "https://mate-desktop.org";
    license = with lib.licenses; [
      gpl2Plus
      lgpl2Plus
      fdl11Plus
    ];
    platforms = lib.platforms.unix;
  };
})
