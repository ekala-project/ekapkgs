# Capture the window on Qt's offscreen platform without a running model.
{
  runCommand,
  makeFontsConf,
  dejavu_fonts,
  desktop-file-utils,
  ffmpeg,
  dbus,
  glib,
  flowtunes,
}:

runCommand "flowtunes-smoke-test"
  {
    nativeBuildInputs = [
      flowtunes
      desktop-file-utils
    ];
    env = {
      FONTCONFIG_FILE = makeFontsConf { fontDirectories = [ dejavu_fonts ]; };
      LC_ALL = "C.UTF-8";
    };
  }
  ''
    export HOME="$TMPDIR/home" XDG_RUNTIME_DIR="$TMPDIR/runtime"
    export QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software
    mkdir -m700 "$HOME" "$XDG_RUNTIME_DIR"
    desktop-file-validate ${flowtunes}/share/applications/flowtunes.desktop
    export OMARCHY_LOOK_SCREENSHOT="$PWD/window.png" OMARCHY_LOOK_SIZE=960x700
    timeout 20 ${dbus}/bin/dbus-run-session --dbus-daemon=${dbus}/bin/dbus-daemon \
      --config-file=${dbus}/share/dbus-1/session.conf -- bash -eu <<'TEST'
    flowtunes &
    pid=$!
    name=org.mpris.MediaPlayer2.flowtunes
    ${glib.bin}/bin/gdbus wait --session --timeout 10 "$name"
    ${glib.bin}/bin/gdbus call --session --dest "$name" --object-path /org/mpris/MediaPlayer2 \
      --method org.freedesktop.DBus.Properties.Get org.mpris.MediaPlayer2.Player PlaybackStatus | grep -F Stopped
    wait "$pid"
    TEST
    ${ffmpeg.bin}/bin/ffprobe -v error -show_entries stream=codec_name,width,height \
      -of csv=p=0 window.png | grep -Fx 'png,960,700'
    touch "$out"
  ''
