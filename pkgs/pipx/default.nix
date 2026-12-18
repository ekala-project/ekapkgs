{
  lib,
  fetchFromGitHub,
  python3Packages,
  installShellFiles,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "pipx";
  version = "1.21.8";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "pypa";
    repo = "pipx";
    tag = finalAttrs.version;
    hash = "sha256-PSvHdp5fDQxg7FwTe18Q/TXO9FezcyXV0BZrF9LkQY8=";
  };

  # Upstream wraps hatchling in python-sbom-backend to embed a PEP 770 SBOM
  # in the wheel; build with hatchling directly instead.
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'build-backend = "python_sbom_backend:hatchling"' 'build-backend = "hatchling.build"' \
      --replace-fail '"python-sbom-backend>=0.1",' "" \
      --replace-fail '"hatchling>=1.32.4",' '"hatchling",'
  '';

  build-system = with python3Packages; [
    docutils
    hatch-fancy-pypi-readme
    hatchling
    hatch-vcs
  ];

  dependencies = with python3Packages; [
    argcomplete
    colorama
    filelock
    packaging
    platformdirs
    userpath
  ];

  # The python-pkgs pin is behind pipx's lower bounds (filelock>=4.2,
  # packaging>=26.3, platformdirs>=4.12.2, hatchling>=1.32.4); pipx only uses
  # long-stable APIs of them (BaseFileLock, packaging.{requirements,specifiers,
  # utils,version}, platformdirs.user_*_path).
  pythonRelaxDeps = [
    "filelock"
    "packaging"
    "platformdirs"
  ];

  nativeBuildInputs = [
    python3Packages.argcomplete
    installShellFiles
  ];

  postInstall = ''
    installShellCompletion --cmd pipx \
      --bash <(register-python-argcomplete pipx --shell bash) \
      --zsh <(register-python-argcomplete pipx --shell zsh) \
      --fish <(register-python-argcomplete pipx --shell fish)
  '';

  pythonImportsCheck = [ "pipx" ];

  meta = {
    description = "Install and run Python applications in isolated environments";
    mainProgram = "pipx";
    homepage = "https://github.com/pypa/pipx";
    changelog = "https://github.com/pypa/pipx/blob/main/docs/changelog.rst";
    license = lib.licenses.mit;
  };
})
