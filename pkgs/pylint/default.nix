{
  lib,
  python3Packages,
  fetchFromGitHub,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "pylint";
  version = "4.1.5";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pylint-dev";
    repo = "pylint";
    rev = "v${finalAttrs.version}";
    hash = "sha256-GJY907Ox96/58MtcxXMR0JsljSTK70FBX77sbTFMH7M=";
  };

  build-system = with python3Packages; [ setuptools ];

  dependencies = with python3Packages; [
    astroid
    dill
    isort
    mccabe
    platformdirs
    tomlkit
  ];

  pythonRelaxDeps = [ "astroid" ];

  meta = {
    description = "Bug and style checker for Python";
    homepage = "https://pylint.readthedocs.io/en/stable/";
    longDescription = ''
      Pylint is a Python static code analysis tool which looks for programming errors,
      helps enforcing a coding standard, sniffs for code smells and offers simple
      refactoring suggestions.
      Pylint is shipped with following additional commands:
      - pyreverse: an UML diagram generator
      - symilar: an independent similarities checker
      - epylint: Emacs and Flymake compatible Pylint
    '';
    license = lib.licenses.gpl2Plus;
    mainProgram = "pylint";
    platforms = lib.platforms.unix;
  };
})
