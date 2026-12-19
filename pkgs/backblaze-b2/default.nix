{
  lib,
  python3Packages,
  fetchFromGitHub,
  installShellFiles,
  execName ? "backblaze-b2",
}:

let
  # b2 5.x requires b2sdk >= 2.13.2, newer than the shared python set provides
  b2sdk = python3Packages.b2sdk.overridePythonAttrs (old: {
    version = "2.13.6";
    src = old.src.override {
      tag = "v2.13.6";
      hash = "sha256-32jIdikavjQQ3jjzOOWSWUyNcZz2LJ02zAZwvhzmQH4=";
    };
    dependencies = old.dependencies ++ [ python3Packages.certifi ];
    pythonRelaxDeps = [ "certifi" ];
  });
in
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "backblaze-b2";
  version = "5.0.4";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "Backblaze";
    repo = "B2_Command_Line_Tool";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FRC4qiDLs3eoIu6pAEGJU1AQJ8en0XJghWRKYO1f2VQ=";
  };

  nativeBuildInputs = with python3Packages; [
    installShellFiles
    argcomplete
  ];

  build-system = with python3Packages; [
    hatchling
    hatch-vcs
  ];

  dependencies = with python3Packages; [
    argcomplete
    arrow
    b2sdk
    certifi
    docutils
    platformdirs
    rst2ansi
    setuptools
    tabulate
    tqdm
  ];

  pythonRelaxDeps = [
    "certifi"
    "docutils"
    "tabulate"
  ];

  nativeCheckInputs = with python3Packages; [
    backoff
    more-itertools
    pexpect
    pytestCheckHook
    pytest-xdist
    tenacity
  ];

  preCheck = ''
    export HOME=$(mktemp -d)
  '';

  disabledTestPaths = [
    # Test requires network
    "test/integration/test_b2_command_line.py"
    "test/integration/test_tqdm_closer.py"
    # it's hard to make it work on nix
    "test/integration/test_autocomplete.py"
    "test/unit/test_console_tool.py"
    # this one causes successive tests to fail
    "test/unit/_cli/test_autocomplete_cache.py"
  ];

  disabledTests = [
    # Autocomplete is not successful in a sandbox
    "test_autocomplete_installer"
    "test_help"
    "test_install_autocomplete"
  ];

  postInstall =
    lib.optionalString (execName != "b2") ''
      mv "$out/bin/b2" "$out/bin/${execName}"
    ''
    + ''
      installShellCompletion --cmd ${execName} \
        --bash <(register-python-argcomplete ${execName}) \
        --zsh <(register-python-argcomplete ${execName})
    '';

  meta = {
    description = "Command-line tool for accessing the Backblaze B2 storage service";
    homepage = "https://github.com/Backblaze/B2_Command_Line_Tool";
    changelog = "https://github.com/Backblaze/B2_Command_Line_Tool/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "backblaze-b2";
    platforms = lib.platforms.unix;
  };
})
