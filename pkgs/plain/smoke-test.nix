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
  plain,
}:

runCommand "plain-smoke-test"
  {
    nativeBuildInputs = [
      plain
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
    export desktop=${plain}/share/applications/plain.desktop
    desktop-file-validate "$desktop"
    test -s ${plain}/share/icons/hicolor/scalable/apps/plain.svg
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
    printf 'enabled = false\n' > settings.toml
    ln -s settings.toml config.toml
    launch 'config[.]toml' "$PWD/config.toml"
    xdotool key ctrl+a
    xdotool type 'enabled = true'
    xdotool key ctrl+s
    until grep -Fxq 'enabled = true' settings.toml; do sleep 0.1; done
    test -L config.toml
    TEST
    touch "$out"
  ''
