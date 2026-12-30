{
  lib,
  python3Packages,
  fetchFromGitHub,
  gitMinimal,
  stdenv,
  installShellFiles,
  writableTmpDirAsHomeHook,
}:

python3Packages.buildPythonPackage (finalAttrs: {
  pname = "commitizen";
  version = "4.21.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "commitizen-tools";
    repo = "commitizen";
    tag = "v${finalAttrs.version}";
    hash = "sha256-CJJD1FQR1nqPi71qO3a3W/TeLU+be7qOC9p6Cweek/M=";
  };

  pythonRelaxDeps = [
    "argcomplete"
    "decli"
    "prompt-toolkit"
    "termcolor"
  ];

  build-system = with python3Packages; [ uv-build ];

  nativeBuildInputs = [ installShellFiles ];

  dependencies = with python3Packages; [
    argcomplete
    charset-normalizer
    colorama
    decli
    deprecated
    importlib-metadata
    jinja2
    packaging
    prompt-toolkit
    pyyaml
    questionary
    termcolor
    tomlkit
  ];

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ gitMinimal ])
  ];

  nativeCheckInputs = [
    gitMinimal
    writableTmpDirAsHomeHook
  ]
  ++ (with python3Packages; [
    argcomplete
    py
    pytest-freezer
    pytest-mock
    pytest-regressions
    pytestCheckHook
  ]);

  pythonImportsCheck = [ "commitizen" ];

  # The tests require a functional git installation
  preCheck = ''
    git config --global user.name "Nix Builder"
    git config --global user.email "nix-builder@nixos.org"
    git init .
  '';

  # NB: These tests require complex GnuPG setup
  disabledTests = [
    "test_bump_minor_increment_signed"
    "test_bump_minor_increment_signed_config_file"
    "test_bump_on_git_with_hooks_no_verify_enabled"
    "test_bump_on_git_with_hooks_no_verify_disabled"
    "test_bump_pre_commit_changelog"
    "test_bump_pre_commit_changelog_fails_always"
    "test_get_commits_with_signature"
    # fatal: not a git repository (or any of the parent directories): .git
    "test_commitizen_debug_excepthook"
    # pytest 9 generates index-based ids for multi-line parameters, so the
    # pytest-regressions data files named after the message are not found
    "test_breaking_change_content_v1_beta"
  ];

  postInstall =
    let
      register-python-argcomplete = lib.getExe' python3Packages.argcomplete "register-python-argcomplete";
    in
    lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
      installShellCompletion --cmd cz \
        --bash <(${register-python-argcomplete} --shell bash $out/bin/cz) \
        --zsh <(${register-python-argcomplete} --shell zsh $out/bin/cz) \
        --fish <(${register-python-argcomplete} --shell fish $out/bin/cz)
    '';

  meta = {
    description = "Tool to create committing rules for projects, auto bump versions, and generate changelogs";
    homepage = "https://github.com/commitizen-tools/commitizen";
    changelog = "https://github.com/commitizen-tools/commitizen/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "cz";
  };
})
