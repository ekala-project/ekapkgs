{
  runCommand,
  omasnap,
  desktop-file-utils,
  xdotool,
  xvfb-run,
  ffmpeg,
  makeFontsConf,
  dejavu_fonts,
}:

runCommand "omasnap-smoke-test"
  {
    nativeBuildInputs = [
      omasnap
      desktop-file-utils
      xdotool
      xvfb-run
    ];
    env = {
      FONTCONFIG_FILE = makeFontsConf { fontDirectories = [ dejavu_fonts ]; };
      LC_ALL = "C.UTF-8";
    };
  }
  ''
    export HOME="$TMPDIR/home" XDG_RUNTIME_DIR="$TMPDIR/runtime"
    export OMASNAP_SCREENSHOT_DIR="$HOME/saved" QT_QPA_PLATFORM=xcb
    mkdir -m700 "$HOME" "$XDG_RUNTIME_DIR"
    desktop-file-validate ${omasnap}/share/applications/omasnap.desktop
    ${ffmpeg}/bin/ffmpeg -v error -f lavfi -i color=black:size=640x480 -frames:v 1 source.png

    # Exercise the windowed editor without capturing a host display.
    xvfb-run -a timeout 30 bash -eu <<'TEST'
    omasnap --version | grep -Fx 'omasnap ${omasnap.version}'
    omasnap --notify --editor window --file "$PWD/source.png" &
    pid=$!
    window=$(xdotool search --sync --onlyvisible --name '^Screenshot source[.]png$')
    xdotool windowfocus --sync "$window"
    xdotool windowsize --sync "$window" 1024 768
    xdotool key c 1
    xdotool mousemove --window "$window" 512 500 click 1
    xdotool key ctrl+s
    wait "$pid"
    TEST

    # The numbered marker must have changed the original blank image.
    ${ffmpeg}/bin/ffmpeg -v error -i "$OMASNAP_SCREENSHOT_DIR"/*.png \
      -vf format=gray -frames:v 1 -f rawvideo pixels
    test "$(wc -c < pixels)" = "$((640*480))"
    tr -d "\000" < pixels > nonblack
    test -s nonblack
    touch "$out"
  ''
