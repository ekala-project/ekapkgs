{
  lib,
  fetchFromGitHub,
  python3Packages,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "mutmut";
  version = "3.7.0";
  pyproject = true;

  src = fetchFromGitHub {
    repo = "mutmut";
    owner = "boxed";
    tag = finalAttrs.version;
    hash = "sha256-jqJWFEYXVA6WizDO34iiyUmElGUBqsqPPyKS8AUJ7ZY=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail '"uv_build>=0.9.5,<0.10.0"' '"uv_build"'
  '';

  build-system = with python3Packages; [ uv-build ];

  dependencies = with python3Packages; [
    click
    coverage
    libcst
    pytest
    setproctitle
    textual
  ];

  pythonImportsCheck = [ "mutmut" ];

  meta = {
    description = "Mutation testing system for Python, with a strong focus on ease of use";
    mainProgram = "mutmut";
    homepage = "https://github.com/boxed/mutmut";
    changelog = "https://github.com/boxed/mutmut/blob/${finalAttrs.version}/HISTORY.rst";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
  };
})
