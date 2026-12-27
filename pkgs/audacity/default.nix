{
  lib,
  stdenv,
  fetchurl,

  # nativeBuildInputs
  cmake,
  git,
  gtk3,
  linuxHeaders,
  ninja,
  pkg-config,
  python3,
  qt6,

  # buildInputs
  alsa-lib,
  expat,
  ffmpeg,
  flac,
  freetype,
  harfbuzz,
  lame,
  libjack2,
  libogg,
  libopus,
  libsndfile,
  libvorbis,
  mpg123,
  opusfile,
  portaudio,
  pugixml,
  utf8cpp,
  wavpack,
  wxwidgets_3_2,
  zlib,
}:
let
  wxwidgets = wxwidgets_3_2.override { withWebKit = false; };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "audacity";
  version = "4.0.0";

  src = fetchurl {
    url = "https://github.com/audacity/audacity/releases/download/Audacity-${finalAttrs.version}/audacity-sources-${finalAttrs.version}.tar.xz";
    hash = "sha256-spB2+Z+l0vUi0AHbRyqJbbgfnv/v0VlIyUBXF1OFgFg=";
  };

  postPatch = ''
    # Unity builds cause a name clash with Qt 6.12's generated QML code.
    substituteInPlace muse/framework/extensions/qml/Muse/Extensions/CMakeLists.txt \
      --replace-fail 'ALIAS muse::extensions_qml' 'NO_UNITY ALIAS muse::extensions_qml'
    substituteInPlace au3/libraries/au3-files/FileNames.cpp \
      --replace-fail /usr/include/linux/magic.h ${linuxHeaders}/include/linux/magic.h
  '';

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    git
    gtk3.wrapGAppsHook
    linuxHeaders
    ninja
    pkg-config
    python3
    qt6.qttools
    qt6.wrapQtAppsHook
    wxwidgets
  ];

  buildInputs = [
    alsa-lib
    expat
    ffmpeg
    flac
    freetype
    harfbuzz
    lame
    libjack2
    libogg
    libopus
    libsndfile
    libvorbis
    mpg123
    opusfile
    portaudio
    pugixml
    qt6.qt5compat
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtnetworkauth
    qt6.qtshadertools
    qt6.qtsvg
    qt6.qtwayland
    utf8cpp
    wavpack
    wxwidgets
    zlib
  ];

  cmakeEntries = {
    AU4_BUILD_MODE = "release";
    EXTDEPS_OVERRIDE_ALL = "SYSTEM";
    MUSE_COMPILE_USE_CCACHE = false;
    MUSE_ENABLE_UNIT_TESTS = false;
    MUSE_MODULE_DIAGNOSTICS_CRASHPAD_CLIENT = false;
  };

  preConfigure = ''
    setCMakeEntry EXTDEPS_CACHE "$PWD/offline-deps"
  '';

  qtWrapperArgs = [
    "--prefix"
    "LD_LIBRARY_PATH"
    ":"
    (lib.makeLibraryPath [
      ffmpeg
      libjack2
    ])
  ];

  dontWrapGApps = true;
  preFixup = ''
    qtWrapperArgs+=("''${gappsWrapperArgs[@]}")
  '';

  strictDeps = true;

  meta = {
    description = "Sound editor with graphical UI";
    mainProgram = "audacity";
    homepage = "https://www.audacityteam.org";
    changelog = "https://github.com/audacity/audacity/releases/tag/Audacity-${finalAttrs.version}";
    license = lib.licenses.AND [
      lib.licenses.gpl2Plus
      lib.licenses.gpl3Only
      lib.licenses.cc-by-30
    ];
    platforms = lib.platforms.linux;
  };
})
