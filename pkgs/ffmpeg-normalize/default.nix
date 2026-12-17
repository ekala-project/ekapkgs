{
  lib,
  python3Packages,
  fetchPypi,
  ffmpeg,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "ffmpeg-normalize";
  version = "1.46.6";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) version;
    pname = "ffmpeg_normalize";
    hash = "sha256-ZsxVFBj8Iqt/Clx3PTuY2Lx4i5ISFHKLPeN8Z5lSvlk=";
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
  };
})
