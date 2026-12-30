{
  lib,
  python3Packages,
  fetchPypi,
}:

python3Packages.buildPythonPackage rec {
  pname = "lesscpy";
  version = "0.16.1";
  pyproject = true;

  src = fetchPypi {
    inherit pname version;
    hash = "sha256-KJG8LtAsOpjao+792fCZl4MnjoREeWXqJaIpcGAlId4=";
  };

  build-system = with python3Packages; [ setuptools ];

  dependencies = with python3Packages; [
    ply
    six
  ];

  nativeCheckInputs = with python3Packages; [ pytestCheckHook ];

  pythonImportsCheck = [ "lesscpy" ];

  meta = {
    description = "Python LESS Compiler";
    mainProgram = "lesscpy";
    homepage = "https://github.com/lesscpy/lesscpy";
    license = lib.licenses.mit;
  };
}
