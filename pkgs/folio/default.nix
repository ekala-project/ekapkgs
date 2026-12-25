{
  lib,
  stdenv,
  fetchFromGitHub,
  callPackage,
  cmake,
  pkg-config,
  qt6,
  glib,
  libarchive,
  xdg-terminal-exec,
  poppler-utils,
  wayland,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "folio";
  version = "0.8.6";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "folio";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4mhmc4+evZ8I6y4k4/PfAMejif2xDX4CymHdVlOWscc=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    glib
    wayland
    zlib
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtimageformats
    qt6.qtmultimedia
    qt6.qtsvg
    qt6.qtwayland
    qt6.qtwebengine # QtQuick.Pdf previews
  ];

  cmakeEntries = {
    BUILD_TESTING = false;
  };

  # Archive operations, terminal launch and PDF thumbnails run external tools.
  qtWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    "${lib.makeBinPath [
      libarchive
      xdg-terminal-exec
      poppler-utils
    ]}"
  ];

  passthru.tests.smoke = callPackage ./smoke-test.nix { folio = finalAttrs.finalPackage; };

  meta = {
    description = "Quiet, keyboard-first file manager for Omarchy";
    homepage = "https://github.com/omacom/folio";
    license = lib.licenses.mit;
    mainProgram = "folio";
    platforms = lib.platforms.linux;
  };
})
