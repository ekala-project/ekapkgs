{
  lib,
  python3Packages,
  fetchPypi,
  ffmpeg,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "ffmpeg-normalize";
  version = "1.46.2";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) version;
    pname = "ffmpeg_normalize";
    hash = "sha256-XLh8Jnt79yaf7wkuz7XaxoKPcAwRUGDInyO58++WJhw=";
  };

  build-system = with python3Packages; [ uv-build ];

  dependencies =
    with python3Packages;
    [
      ffmpeg-progress-yield
      mutagen
      rich
      rich-argparse
    ]
    ++ [ ffmpeg ];

  checkPhase = ''
    runHook preCheck

    $out/bin/ffmpeg-normalize --help > /dev/null

    runHook postCheck
  '';

  meta = {
    description = "Normalize audio via ffmpeg";
    homepage = "https://github.com/slhck/ffmpeg-normalize";
    license = lib.licenses.mit;
    mainProgram = "ffmpeg-normalize";
    platforms = lib.platforms.unix;
  };
})
