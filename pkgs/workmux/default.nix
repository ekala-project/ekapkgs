{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  git,
  installShellFiles,
  testers,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "workmux";
  version = "0.1.286";

  src = fetchFromGitHub {
    owner = "raine";
    repo = "workmux";
    tag = "v${finalAttrs.version}";
    hash = "sha256-1LYXwMDvn0cD60oICJjUYf4uN5AjWPoTML/FDbY9Wvo=";
  };

  cargoHash = "sha256-eG/Em6fpDD25WyeKh5xclUybiOLN95DVAyz9+EakoGo=";

  # TODO(corepkgs): install the bundled agent skills (upstream uses installAgentSkills)
  nativeBuildInputs = [ installShellFiles ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    export HOME=$(mktemp -d)
    installShellCompletion --cmd workmux \
      --bash <($out/bin/workmux completions bash) \
      --fish <($out/bin/workmux completions fish) \
      --zsh <($out/bin/workmux completions zsh)
  '';

  # tests create git repositories
  nativeCheckInputs = [
    git
    writableTmpDirAsHomeHook
  ];

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    # workmux creates its log directory under $HOME on startup
    command = "HOME=$TMPDIR workmux --version";
    version = finalAttrs.version;
  };

  meta = {
    description = "Git worktrees + tmux windows for zero-friction parallel dev";
    homepage = "https://github.com/raine/workmux";
    changelog = "https://github.com/raine/workmux/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "workmux";
    platforms = lib.platforms.all;
  };
})
