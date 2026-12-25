{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  qt6,
  fontconfig,
  glib,
  libarchive,
  xdg-terminal-exec,
  poppler-utils,
  wayland,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "folio";
  version = "0.8.7";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "folio";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qv7+JPa//0fEZhP2y13YbO8s285XSHtVtfJ8BJQtFlY=";
  };

  cmakeEntries = {
    BUILD_TESTING = false;
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    fontconfig
    glib
    wayland
    qt6.qtwebengine # QtQuick.Pdf previews
    zlib
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtimageformats
    qt6.qtmultimedia
    qt6.qtsvg
    qt6.qtwayland
  ];

  # Archive operations, terminal launch and PDF thumbnails run external tools.
  qtWrapperArgs = [
    "--prefix PATH : ${
      lib.makeBinPath [
        libarchive
        xdg-terminal-exec
        poppler-utils
      ]
    }"
  ];

  meta = {
    description = "Omarchy's quiet, keyboard-first file manager";
    homepage = "https://github.com/omacom/folio";
    license = lib.licenses.mit;
    mainProgram = "folio";
    platforms = lib.platforms.linux;
  };
})
