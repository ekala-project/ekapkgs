{
  lib,
  fetchFromGitHub,
  python3Packages,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "pybugz";
  version = "0.16";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "williamh";
    repo = "pybugz";
    tag = finalAttrs.version;
    hash = "sha256-yumHnf/3AkOuuMfK9R0/eF9DQ2eK4RXdPs63hEatyyM=";
  };

  build-system = [ python3Packages.flit-core ];

  pythonImportsCheck = [ "bugz" ];

  # no tests

  meta = {
    homepage = "https://github.com/williamh/pybugz";
    description = "Command line interface for Bugzilla";
    mainProgram = "bugz";
    license = lib.licenses.gpl2Plus;
  };
})
