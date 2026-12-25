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
  xdotool,
  xvfb-run,
  omacut,
}:

stdenv.mkDerivation {
  name = "omacut-smoke-test";

  inherit (omacut) src buildInputs preConfigure;

  nativeBuildInputs = omacut.nativeBuildInputs ++ [
    desktop-file-utils
    xdotool
    xvfb-run
  ];

  dontWrapQtApps = true;

  sourceRoot = "${omacut.src.name}/tests";

  qmakeFlags = [
    "backend_tests.pro"
    "QMAKE_CXXFLAGS+=-Wno-sfinae-incomplete"
  ];

  installPhase = ''
    export HOME="$TMPDIR/home" XDG_RUNTIME_DIR="$TMPDIR/runtime"
    export QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software LC_ALL=C.UTF-8
    export FONTCONFIG_FILE=${makeFontsConf { fontDirectories = [ dejavu_fonts ]; }}
    mkdir -m700 "$HOME" "$XDG_RUNTIME_DIR"
    desktop-file-validate ${omacut}/share/applications/omacut.desktop
    ${ffmpeg}/bin/ffmpeg -v error -f lavfi -i color=blue:size=320x180 -t 1 clip.mp4
    # The file name only appears in the title once ffprobe has read the duration.
    QT_QPA_PLATFORM=xcb xvfb-run -a timeout 20 bash -eu <<'TEST'
    ${omacut}/bin/omacut "$PWD/clip.mp4" &
    pid=$!
    window=$(xdotool search --sync --onlyvisible --name '^omacut .*clip[.]mp4$')
    xdotool windowfocus --sync "$window" key q
    wait "$pid"
    TEST

    export QML_IMPORT_PATH="${qt6.qtdeclarative}/${qt6.qtbase.qtQmlPrefix}:${qt6.qtmultimedia}/${qt6.qtbase.qtQmlPrefix}"
    export QT_PLUGIN_PATH="${qt6.qtmultimedia}/${qt6.qtbase.qtPluginPrefix}:${qt6.qtbase}/${qt6.qtbase.qtPluginPrefix}"
    PATH="${lib.makeBinPath [ ffmpeg ]}:$PATH" timeout 120 ./backend_tests
    touch "$out"
  '';
}
