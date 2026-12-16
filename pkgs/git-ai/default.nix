{
  lib,
  rustPlatform,
  fetchFromGitHub,
  gitMinimal,
  perl,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "git-ai";
  version = "1.7.8";

  src = fetchFromGitHub {
    owner = "git-ai-project";
    repo = "git-ai";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qrdfIHnqMhRtRGWF2RME46nFl3uRS3JX6j+2+gp7y3Y=";
  };

  cargoHash = "sha256-O2pVYJcitKjCmu33QdIu9UpzqphzMDoFAyRNkyf66IU=";

  nativeBuildInputs = [ perl ];

  postPatch = ''
    substituteInPlace src/config.rs \
      --replace-fail '"/usr/bin/git"' '"${gitMinimal}/bin/git"'
    substituteInPlace src/authorship/virtual_attribution.rs \
      --replace-fail 'Command::new("git")' 'Command::new("${gitMinimal}/bin/git")'
  '';

  cargoBuildFlags = [
    "--bin"
    "git-ai"
  ];

  # Run a pure unit-test subset that needs no daemon/socket orchestration.
  cargoTestFlags = [
    "--lib"
    "uuid::"
  ];

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  versionCheckProgramArg = "version";

  meta = {
    description = "Git extension for tracking AI-generated code in repositories";
    homepage = "https://github.com/git-ai-project/git-ai";
    changelog = "https://github.com/git-ai-project/git-ai/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    mainProgram = "git-ai";
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
