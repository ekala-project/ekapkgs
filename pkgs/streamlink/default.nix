{
  lib,
  python3Packages,
  fetchPypi,
  extras ? [ ],
}:

python3Packages.buildPythonApplication rec {
  pname = "streamlink";
  version = "8.7.0";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-enO3DlxcXSMw4oLfUW+8HBHmv6DCbbMC/7pqDq4ya0U=";
  };

  nativeBuildInputs = with python3Packages; [
    setuptools
  ];

  nativeCheckInputs = with python3Packages; [
    pytestCheckHook
    mock
    requests-mock
    freezegun
    pytest-trio
    pytest-cov-stub
    # build_backend/ tests import setuptools
    setuptools
  ];

  disabledTests = [
    # requires ffmpeg to be in PATH
    "test_no_cache"
  ];

  propagatedBuildInputs =
    with python3Packages;
    [
      certifi
      isodate
      lxml
      pycountry
      pycryptodome
      pysocks
      requests
      trio
      trio-websocket
      urllib3
      websocket-client
    ]
    ++ lib.flatten (lib.attrVals extras optional-dependencies);

  optional-dependencies = with python3Packages; {
    decompress = urllib3.optional-dependencies.brotli ++ urllib3.optional-dependencies.zstd;
  };

  meta = {
    changelog = "https://streamlink.github.io/changelog.html";
    description = "CLI for extracting streams from various websites to video player of your choosing";
    homepage = "https://streamlink.github.io/";
    license = lib.licenses.bsd2;
    mainProgram = "streamlink";
  };
}
