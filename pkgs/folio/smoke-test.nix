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
  folio,
}:

runCommand "folio-smoke-test"
  {
    nativeBuildInputs = [
      folio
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
    export desktop=${folio}/share/applications/folio.desktop
    desktop-file-validate "$desktop"
    test -s ${folio}/share/icons/hicolor/scalable/apps/folio.svg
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
    desktop-file-validate ${folio}/share/applications/folio-chooser.desktop
    mkdir Documents
    touch Documents/notes.txt
    launch '^Documents$' "$PWD/Documents"
    # The file pane starts accepting input once the compositor settles.
    until [ "$(xclip -selection clipboard -o 2>/dev/null)" = "$PWD/Documents/notes.txt" ]; do
      xdotool key ctrl+a ctrl+shift+c
      sleep 0.1
    done
    TEST
    touch "$out"
  ''
