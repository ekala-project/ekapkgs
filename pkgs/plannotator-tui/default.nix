{
  lib,
  fetchFromGitHub,
  gitMinimal,
  procps,
  rustPlatform,
  testers,
  versionCheckHook,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "plannotator-tui";
  version = "0.24.0";

  src = fetchFromGitHub {
    owner = "plannotator";
    repo = "plannotator-tui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Ys6WJpspPb754aiaafxEHFOrRQ7e1gKcyXhktWwELPU=";
  };

  cargoHash = "sha256-W8QDmNy0x18rgHEbfQkTzdURy2DulItaHWJ+vf5Znss=";

  # the review tests create and read git repositories, and stopped jobs are
  # found with `ps`
  nativeCheckInputs = [
    gitMinimal
    procps
  ];

  # The rex/hc integration tests run the binary with PATH set to the fakes
  # followed by /usr/bin:/bin; keep the build's PATH so it still finds git.
  postPatch = ''
    substituteInPlace crates/plannotator-tui/tests/rex_hc_review.rs \
      --replace-fail 'format!("{}:/usr/bin:/bin", fake.display())' \
                     'format!("{}:{}", fake.display(), std::env::var("PATH").unwrap_or_default())'
  '';

  preCheck = ''
    export HOME=$(mktemp -d)
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    version = finalAttrs.version;
  };

  meta = {
    description = "Annotate Markdown in the terminal and send feedback to coding agents";
    homepage = "https://github.com/plannotator/plannotator-tui";
    changelog = "https://github.com/plannotator/plannotator-tui/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "plannotator-tui";
    platforms = lib.platforms.unix;
  };
})
