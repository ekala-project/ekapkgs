{
  lib,
  coreutils,
  fetchFromGitHub,
  rustPlatform,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "cc-switch-cli";
  version = "5.13.0";

  src = fetchFromGitHub {
    owner = "SaladDay";
    repo = "cc-switch-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0sbRCQtbR1+54+CByTYdQL0cXAOT+wlMnX9LQ6SiKKM=";
  };

  cargoRoot = "src-tauri";

  buildAndTestSubdir = "src-tauri";

  cargoHash = "sha256-saKyQZ0cKQolA4PphPFcOjex2vB4UBGh+LlL3c4r4UQ=";

  # Many tests swap process-wide environment variables (HOME, PATH, ...) and
  # race each other when run in parallel
  dontUseCargoParallelTests = true;

  # Upstream CI only runs the unit tests and a few integration tests; many of
  # the other integration tests are out of date (they assert behaviour the code
  # no longer has, e.g. $EDITOR being used for prompts), so run the same set.
  # tui_terminal_hangup is left out: it needs a terminal.
  cargoTestFlags = [
    "--lib"
    "--bins"
    "--test=proxy_database"
  ];

  preCheck = ''
    # there is no /bin/cat in the sandbox
    substituteInPlace src-tauri/src/cli/tui/clipboard.rs \
      --replace-fail '"/bin/cat"' '"${coreutils}/bin/cat"'
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  meta = {
    description = "CLI version of CC Switch - All-in-One Assistant for Claude Code, Codex & Gemini CLI";
    homepage = "https://github.com/SaladDay/cc-switch-cli";
    changelog = "https://github.com/SaladDay/cc-switch-cli/releases/tag/v${finalAttrs.version}";
    downloadPage = "https://github.com/SaladDay/cc-switch-cli/releases";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.fromSource ];
    mainProgram = "cc-switch";
    platforms = lib.platforms.unix;
  };
})
