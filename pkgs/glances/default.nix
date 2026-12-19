{
  lib,
  fetchFromGitHub,
  python3Packages,
  which,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "glances";
  version = "5.0.0.1";
  pyproject = true;
  disabled = python3Packages.isPyPy;

  src = fetchFromGitHub {
    owner = "nicolargo";
    repo = "glances";
    tag = "v${finalAttrs.version}";
    hash = "sha256-QmfOwV5IQzHPTbb6RsbNfuYEBVxflxZ0XccTwJ8U9Rs=";
  };

  build-system = with python3Packages; [ setuptools ];

  dependencies =
    with python3Packages;
    [
      defusedxml
      packaging
      psutil
      pyinstrument
      fastapi
      uvicorn
      requests
      jinja2
      python-jose
      prometheus-client
      shtab
    ]
    ++ [ which ];

  meta = {
    homepage = "https://nicolargo.github.io/glances/";
    description = "Cross-platform curses-based monitoring tool";
    mainProgram = "glances";
    license = lib.licenses.lgpl3Only;
    platforms = lib.platforms.unix;
  };
})
