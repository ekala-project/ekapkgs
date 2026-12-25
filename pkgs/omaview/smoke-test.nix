{
  runCommand,
  omaview,
  python3,
  ffmpeg,
  desktop-file-utils,
}:

runCommand "omaview-smoke-test"
  {
    nativeBuildInputs = [
      python3
      desktop-file-utils
    ];
  }
  ''
    desktop-file-validate ${omaview}/share/applications/omaview.desktop
    # Only the fixture generator gets FFmpeg. Omaview must find its own tools.
    substitute ${omaview.src}/tests/test_cli.py test_cli.py \
      --replace-fail '["ffmpeg",' '["${ffmpeg}/bin/ffmpeg",'
    export OMAVIEW=${omaview}/bin/omaview
    python3 test_cli.py -v
    touch "$out"
  ''
