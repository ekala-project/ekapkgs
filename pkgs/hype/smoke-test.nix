{
  runCommand,
  hype,
  ffmpeg,
  unzip,
  desktop-file-utils,
  makeFontsConf,
  dejavu_fonts,
}:

runCommand "hype-smoke-test"
  {
    nativeBuildInputs = [
      hype
      unzip
      desktop-file-utils
    ];
    env = {
      FONTCONFIG_FILE = makeFontsConf { fontDirectories = [ dejavu_fonts ]; };
      LC_ALL = "C.UTF-8";
    };
  }
  ''
    export HOME="$TMPDIR/home" XDG_RUNTIME_DIR="$TMPDIR/runtime" QT_QPA_PLATFORM=offscreen
    mkdir -m700 "$HOME" "$XDG_RUNTIME_DIR"
    desktop-file-validate ${hype}/share/applications/hype.desktop

    # Hype must find its own ffprobe and ffmpeg to convert MPEG-4 to H.264.
    mkdir videos
    ${ffmpeg}/bin/ffmpeg -v error -f lavfi -i color=red:size=320x180 -t 1 -c:v mpeg4 videos/demo.mp4
    printf '# A short talk\n\n---\n\n![fit](demo.mp4)\n' > talk.md
    timeout 30 hype check talk.md
    timeout 60 hype export talk.md talk.pptx
    unzip -tq talk.pptx
    unzip -p talk.pptx 'ppt/media/*.mp4' > embedded.mp4
    ${ffmpeg}/bin/ffprobe -v error -select_streams v:0 -show_entries stream=codec_name,width,height \
      -of csv=p=0 embedded.mp4 | grep -Fx 'h264,320,180'
    touch "$out"
  ''
