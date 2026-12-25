{
  runCommand,
  omawrite,
  desktop-file-utils,
  glib,
  poppler-utils,
  xdotool,
  xvfb-run,
}:

runCommand "omawrite-smoke-test"
  {
    nativeBuildInputs = [
      omawrite
      desktop-file-utils
      glib
      poppler-utils
      xdotool
      xvfb-run
    ];
    env = {
      LC_ALL = "C.UTF-8";
    };
  }
  ''
    desktop=${omawrite}/share/applications/omawrite.desktop
    desktop-file-validate "$desktop"
    grep -Fq 'text/markdown;' "$desktop"
    test -s ${omawrite}/share/icons/hicolor/scalable/apps/omawrite.svg
    test -s ${omawrite}/share/licenses/omawrite/LICENSE
    grep -Fq 'IBM Corp.' ${omawrite}/share/licenses/omawrite/OFL.txt

    export HOME="$TMPDIR/home" XDG_RUNTIME_DIR="$TMPDIR/runtime"
    export QT_QPA_PLATFORM=xcb QT_QUICK_BACKEND=software
    # Keep the print dialog on its PDF backend, even outside a Nix sandbox.
    export CUPS_SERVER="$TMPDIR/no-printers"
    mkdir -m700 "$HOME" "$XDG_RUNTIME_DIR"
    cd "$HOME"
    xvfb-run -a timeout 30 bash -eu -s "$desktop" <<'TEST'
    printf '# Draft\n' > notes.md
    gio launch "$1" "$PWD/notes.md"
    window=$(xdotool search --sync --onlyvisible --name 'notes[.]md - Omawrite')
    xdotool windowfocus --sync "$window"
    xdotool key ctrl+End Return
    xdotool type 'A saved edit'
    xdotool key ctrl+s
    until grep -Fxq 'A saved edit' notes.md; do sleep 0.1; done
    grep -Fxq '# Draft' notes.md

    xdotool key ctrl+p
    xdotool search --sync --onlyvisible --name '^Print' windowfocus --sync
    xdotool key Return
    until pdftotext print.pdf printed.txt 2>/dev/null; do sleep 0.1; done
    grep -Fxq 'Draft' printed.txt
    grep -Fxq 'A saved edit' printed.txt
    pdffonts print.pdf | grep -q 'IBMPlexMono'
    kill "$(xdotool getwindowpid "$window")"
    TEST
    touch "$out"
  ''
