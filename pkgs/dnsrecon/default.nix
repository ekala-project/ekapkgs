{
  lib,
  fetchFromGitHub,
  python3Packages,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "dnsrecon";
  version = "1.7.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "darkoperator";
    repo = "dnsrecon";
    tag = finalAttrs.version;
    hash = "sha256-et7t6nZuZU4CkD276n0RGR2U/9YPOaEPVJK/NU0DNk4=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail "setuptools>=82.0.1" "setuptools"
  '';

  pythonRelaxDeps = true;

  build-system = with python3Packages; [ setuptools ];

  pythonRemoveDeps = [ "slowapi" ];

  dependencies = with python3Packages; [
    dnspython
    loguru
    httpx
    fastapi
    uvicorn
    stamina
    ujson
    lxml
    netaddr
    requests
    setuptools
  ];

  meta = {
    description = "DNS Enumeration script";
    homepage = "https://github.com/darkoperator/dnsrecon";
    license = lib.licenses.gpl2Only;
    mainProgram = "dnsrecon";
    platforms = lib.platforms.unix;
  };
})
