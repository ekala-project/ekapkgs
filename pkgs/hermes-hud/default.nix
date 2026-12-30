{
  lib,
  python3,
  fetchFromGitHub,
  git,
  procps,
  tzdata,
}:

python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "hermes-hud";
  version = "0.6.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "joeynyc";
    repo = "hermes-hud";
    tag = "v${finalAttrs.version}";
    hash = "sha256-YMHMwESgj1zouneuUldN6KsEFtAOEFRwiLY5bU42kzQ=";
  };

  build-system = with python3.pkgs; [ setuptools ];

  dependencies = with python3.pkgs; [
    pyyaml
    textual
    # upstream "neofetch" extra, needed for --neofetch/--br/--fsociety modes
    pyfiglet
  ];

  pythonImportsCheck = [ "hermes_hud" ];

  nativeCheckInputs = [
    python3.pkgs.pytestCheckHook
    # tests create git repos to exercise the projects collector
    git
    # health collector checks pid liveness with `ps`
    procps
  ];

  # timezone tests switch TZ via time.tzset(), which needs libc to find zoneinfo
  preCheck = ''
    export TZDIR=${tzdata}/share/zoneinfo
  '';

  meta = {
    description = "TUI consciousness monitor for Hermes Agent";
    homepage = "https://github.com/joeynyc/hermes-hud";
    changelog = "https://github.com/joeynyc/hermes-hud/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "hermes-hud";
  };
})
