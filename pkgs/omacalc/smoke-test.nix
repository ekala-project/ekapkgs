# Launch the desktop entry under Xvfb and drive the window with xdotool.
{
  runCommand,
  dbus,
  desktop-file-utils,
  glib,
  makeFontsConf,
  dejavu_fonts,
  xclip,
  xdotool,
  xvfb-run,
  omacalc,
}:

runCommand "omacalc-smoke-test"
  {
    nativeBuildInputs = [
      omacalc
      dbus
      desktop-file-utils
      glib
      xclip
      xdotool
      xvfb-run
    ];
    env = {
      FONTCONFIG_FILE = makeFontsConf { fontDirectories = [ dejavu_fonts ]; };
      LC_ALL = "C.UTF-8";
    };
  }
  ''
    export desktop=${omacalc}/share/applications/omacalc.desktop
    desktop-file-validate "$desktop"
    test -s ${omacalc}/share/icons/hicolor/scalable/apps/omacalc.svg
    export HOME="$TMPDIR/home" XDG_RUNTIME_DIR="$TMPDIR/runtime"
    export QT_QPA_PLATFORM=xcb QT_QUICK_BACKEND=software
    mkdir -m700 "$HOME" "$XDG_RUNTIME_DIR"
    cd "$HOME"
    xvfb-run -a dbus-run-session --config-file=${dbus}/share/dbus-1/session.conf -- timeout 30 bash -eu <<'TEST'
    launch() {
      local title=$1
      shift
      gio launch "$desktop" "$@"
      window=$(xdotool search --sync --onlyvisible --name "$title")
      xdotool windowfocus --sync "$window"
      app=$(xdotool getwindowpid "$window")
      trap 'kill "$app"' EXIT
    }
    test -s ${omacalc}/share/licenses/omacalc/OFL.txt
    launch '^Omacalc$'
    xdotool type '42*3+7'
    xdotool key Return ctrl+c
    until [ "$(xclip -selection clipboard -o 2>/dev/null)" = 133 ]; do sleep 0.1; done
    TEST
    touch "$out"
  ''
