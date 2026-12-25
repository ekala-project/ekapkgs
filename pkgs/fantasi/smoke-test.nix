# Capture the window on Qt's offscreen platform without a running model.
{
  runCommand,
  makeFontsConf,
  dejavu_fonts,
  desktop-file-utils,
  ffmpeg,
  fantasi,
}:

runCommand "fantasi-smoke-test"
  {
    nativeBuildInputs = [
      fantasi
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
    desktop-file-validate ${fantasi}/share/applications/fantasi.desktop
    export OMARCHY_LOOK_SCREENSHOT="$PWD/window.png" OMARCHY_LOOK_SIZE=960x700
    if fantasi generate "mountain lake" >result 2>&1; then exit 1; fi
    grep -F 'no image model is running' result
    timeout 20 fantasi open "mountain lake"
    ${ffmpeg.bin}/bin/ffprobe -v error -show_entries stream=codec_name,width,height \
      -of csv=p=0 window.png | grep -Fx 'png,960,700'
    touch "$out"
  ''
