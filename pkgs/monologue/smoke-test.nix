# Upstream's Qt backend test program makes its own media. Run the packaged app
# before adding FFmpeg to the test program's PATH so a broken wrapper cannot
# hide behind the test.
{
  lib,
  stdenv,
  qt6,
  ffmpeg,
  makeFontsConf,
  dejavu_fonts,
  desktop-file-utils,
  monologue,
}:

stdenv.mkDerivation {
  name = "monologue-smoke-test";

  inherit (monologue) src buildInputs preConfigure;

  nativeBuildInputs = monologue.nativeBuildInputs ++ [ desktop-file-utils ];

  dontWrapQtApps = true;

  sourceRoot = "${monologue.src.name}/tests";

  qmakeFlags = [
    "backend_tests.pro"
    "QMAKE_CXXFLAGS+=-Wno-sfinae-incomplete"
  ];

  installPhase = ''
    export HOME="$TMPDIR/home" XDG_RUNTIME_DIR="$TMPDIR/runtime"
    export QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software LC_ALL=C.UTF-8
    export FONTCONFIG_FILE=${makeFontsConf { fontDirectories = [ dejavu_fonts ]; }}
    mkdir -m700 "$HOME" "$XDG_RUNTIME_DIR"
    desktop-file-validate ${monologue}/share/applications/monologue.desktop
    timeout 20 ${monologue}/bin/monologue --smoke-test

    export QML_IMPORT_PATH="${qt6.qtdeclarative}/${qt6.qtbase.qtQmlPrefix}:${qt6.qtmultimedia}/${qt6.qtbase.qtQmlPrefix}"
    export QT_PLUGIN_PATH="${qt6.qtmultimedia}/${qt6.qtbase.qtPluginPrefix}:${qt6.qtbase}/${qt6.qtbase.qtPluginPrefix}"
    PATH="${lib.makeBinPath [ ffmpeg ]}:$PATH" timeout 120 ./backend_tests
    touch "$out"
  '';
}
