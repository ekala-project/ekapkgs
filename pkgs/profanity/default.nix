{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
  cmocka ? null,
  curl,
  expat,
  expect ? null,
  glib,
  libstrophe ? null,
  libmicrohttpd,
  libuuid ? null,
  ncurses,
  openssl,
  pkg-config,
  readline,
  sqlite,

  notifySupport ? true,
  gdk-pixbuf,

  omemoSupport ? true,
  libsignal-protocol-c ? null,
  libgcrypt,
  qrencode ? null,

  pgpSupport ? true,
  gpgme,

  pluginSupport ? true,
  lua,

  traySupport ? true,
  otrSupport ? true,
  libotr ? null,
  avatarScalingSupport ? true,
  spellcheckSupport ? true,
  enchant ? null,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "profanity";
  version = "0.20.0";

  src = fetchFromGitHub {
    owner = "profanity-im";
    repo = "profanity";
    tag = finalAttrs.version;
    hash = "sha256-jULbL2BaqCUizD5muUAwglOn3rryAjnqrBmDIbGBza0=";
  };

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    pkg-config
    ninja
  ];

  buildInputs = [
    curl
    expat
    expect
    glib
    libstrophe
    libmicrohttpd
    libuuid
    ncurses
    openssl
    readline
    sqlite
  ]
  ++ lib.optionals omemoSupport [
    libsignal-protocol-c
    libgcrypt
    qrencode
  ]
  ++ lib.optionals pgpSupport [ gpgme ]
  ++ lib.optionals pluginSupport [ lua ]
  ++ lib.optionals otrSupport [ libotr ]
  ++ lib.optionals spellcheckSupport [ enchant ]
  ++ lib.optionals avatarScalingSupport [ gdk-pixbuf ];

  mesonEntries = {
    tests = false;
  };

  mesonFeatures = {
    notifications = notifySupport;
    plugins = pluginSupport;
    otr = otrSupport;
    pgp = pgpSupport;
    omemo = omemoSupport;
    omemo-qrcode = omemoSupport;
    tray = traySupport;
    gdk-pixbuf = avatarScalingSupport;
    spellcheck = spellcheckSupport;
  };

  meta = {
    homepage = "https://profanity-im.github.io";
    description = "Console based XMPP client";
    mainProgram = "profanity";
    longDescription = ''
      Profanity is a console based XMPP client written in C using ncurses and
      libstrophe, inspired by Irssi.
    '';
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.unix;
  };
})
