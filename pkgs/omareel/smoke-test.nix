{
  runCommand,
  omareel,
  ffmpeg,
  desktop-file-utils,
  makeFontsConf,
  dejavu_fonts,
}:

runCommand "omareel-smoke-test"
  {
    env = {
      FONTCONFIG_FILE = makeFontsConf { fontDirectories = [ dejavu_fonts ]; };
      LC_ALL = "C.UTF-8";
    };
    nativeBuildInputs = [
      omareel
      ffmpeg
      desktop-file-utils
    ];
  }
  ''
    unset DISPLAY WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE DBUS_SESSION_BUS_ADDRESS
    export HOME="$TMPDIR/home" XDG_RUNTIME_DIR="$TMPDIR/runtime"
    export QT_QPA_PLATFORM=offscreen OMAREEL_EXPORT_ENCODER=x264
    mkdir -m700 "$HOME" "$XDG_RUNTIME_DIR"

    desktop-file-validate ${omareel}/share/applications/omareel.desktop
    omareel --version
    test "$(omareel --version)" = "$(omarecord --version)"

    # Render the application's own windows on Qt's offscreen platform.
    export OMAREEL_SCREENSHOT_DELAY_MS=500
    OMAREEL_SCREENSHOT="$PWD/launcher.png" timeout 20 omareel
    test -s launcher.png

    # A valid MP4 can still contain black frames. Check a pixel inside the clip.
    mkdir sample.omareel
    echo '{"fps":30,"first_frame_us":0}' > sample.omareel/capture.json
    touch sample.omareel/input.jsonl
    ffmpeg -v error -f lavfi -i color=red:size=320x180:rate=30 -t 1 -c:v libx264 sample.omareel/screen.mp4
    omareel probe sample.omareel
    OMAREEL_SCREENSHOT="$PWD/editor.png" timeout 20 omareel edit sample.omareel
    test -s editor.png
    timeout 40 omareel export sample.omareel -o "$PWD/result.mp4" --width 320 --fps 30 --quality low
    ffprobe -v error -count_frames -select_streams v:0 -show_entries stream=codec_name,width,height,nb_read_frames \
      -of csv=p=0 result.mp4 | grep -Fx 'h264,320,180,30'
    ffmpeg -v error -ss 0.5 -i result.mp4 -vf 'crop=32:32:100:64,scale=1:1,format=rgb24' \
      -frames:v 1 -f rawvideo - | od -An -tu1 | awk '$1 > 150 && $2 < 90 && $3 < 90 { ok=1 } END { exit !ok }'
    touch "$out"
  ''
