{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  pkg-config,
  sphinx ? null,
  glib,
  ncurses,
  libmpdclient,
  gettext,
  boost,
  fmt,
  pcre2,
  avahi,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ncmpc";
  version = "0.55";

  src = fetchFromGitHub {
    owner = "MusicPlayerDaemon";
    repo = "ncmpc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5hMFSFN5A4zbE8Mr9Jae/ore/zd8atPspaiImBtIFfA=";
  };

  buildInputs = [
    glib
    ncurses
    libmpdclient
    boost
    fmt
    pcre2
    avahi
  ];

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    ninja
    pkg-config
    gettext
  ]
  ++ lib.optionals (sphinx != null) [ sphinx ];

  mesonFeatures = {
    lirc = false;
  };

  outputs = [
    "out"
    "doc"
  ];

  meta = {
    description = "Curses-based interface for MPD (music player daemon)";
    homepage = "https://www.musicpd.org/clients/ncmpc/";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.unix;
    badPlatforms = lib.platforms.darwin;
    mainProgram = "ncmpc";
  };
})
