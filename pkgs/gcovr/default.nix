{
  lib,
  python3Packages,
  fetchFromGitHub,
  writableTmpDirAsHomeHook,
  gitMinimal,
  gcc14,
  cmake,
  ninja,
}:

python3Packages.buildPythonPackage (finalAttrs: {
  pname = "gcovr";
  version = "8.9";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "gcovr";
    repo = "gcovr";
    tag = finalAttrs.version;
    hash = "sha256-+Td58+YAOYv35d+OKnHBF2lYEkWHqVoHOqmPAY6zezg=";
  };

  build-system = with python3Packages; [
    hatchling
    hatch-fancy-pypi-readme
    hatch-vcs
  ];

  # pythonRelaxDeps do not work on pyproject.toml
  preBuild = ''
    substituteInPlace pyproject.toml \
      --replace-fail "hatchling==1.27.0" "hatchling"
    substituteInPlace pyproject.toml \
      --replace-fail "hatch-fancy-pypi-readme==25.1.0" "hatch-fancy-pypi-readme>=25.1.0"
    substituteInPlace pyproject.toml \
      --replace-fail "hatch-vcs==0.5.0" "hatch-vcs>=0.5.0"
  '';

  dependencies = with python3Packages; [
    colorlog
    jinja2
    lxml
    pygments
  ];

  pythonImportsCheck = [
    "gcovr"
    "gcovr.configuration"
  ];

  preCheck = ''
    rm -rf src # this causes some pycache issues
    rm -rf admin/bump_version.py
    # The reference outputs only go up to gcc 14 (gcov output differs between
    # versions), and the tests look for gcov next to $CC, which the cc wrapper
    # doesn't ship.
    mkdir -p "$TMPDIR/cc-bin"
    ln -s ${gcc14}/bin/gcc ${gcc14}/bin/g++ ${lib.getBin gcc14.cc}/bin/gcov "$TMPDIR/cc-bin/"
    export CC="$TMPDIR/cc-bin/gcc"
    # The references were generated without hardening flags
    export NIX_HARDENING_ENABLE=
    # gcov stubs use #!/usr/bin/env
    patchShebangs tests
  '';

  nativeCheckInputs = with python3Packages; [
    writableTmpDirAsHomeHook
    pytestCheckHook
    pytest-check
    pytest-env
    pytest-xdist
    pytest-timeout
    yaxmldiff
    nox
    requests
    gitMinimal
    cmake
    ninja
  ];

  disabledTests = [
    # too fragile
    "test_build"
    "test_example"
    # assert 40 == 30 on log levels
    "test_multiple_output_formats_to_stdout"
    "test_multiple_output_formats_to_stdout_1"
    # Reference output differs with ekapkgs' gcc 14 (branch block ids)
    "test_decisions"
    # Reference data source names hash the build directory
    "test_different_branches"
  ];

  meta = {
    description = "Python script for summarizing gcov data";
    homepage = "https://www.gcovr.com/";
    changelog = "https://github.com/gcovr/gcovr/blob/${finalAttrs.src.tag}/CHANGELOG.rst";
    license = lib.licenses.bsd0;
    mainProgram = "gcovr";
    platforms = lib.platforms.unix;
  };
})
