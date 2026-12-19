{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "brush";
  version = "0.6.0";

  src = fetchFromGitHub {
    owner = "reubeno";
    repo = "brush";
    tag = "brush-core-v${finalAttrs.version}";
    hash = "sha256-Tse+X4b6rIDRtuOTszoZv4GbOJtK5VBNpRg2IBQtPq4=";
  };

  cargoHash = "sha256-Alp3lXnUEteqYxq/8LXI6RPfpBiC8kfTeOufSFkAYF8=";

  # Every test target but brush-compat-tests, the bash-oracle comparison suite:
  # in the build sandbox it hung (no output, no child processes) in one run and
  # took cargo down with SIGUSR1 (exit 138) in another; its signal cases send
  # SIGUSR1 around.
  cargoTestFlags = [
    "--lib"
    "--bins"
    "--test=brush-integration-tests"
    "--test=brush-version-tests"
    "--test=brush-interactive-tests"
    "--test=brush-completion-tests"
    "--test=pty_help_tests"
    "--test=pty_startup_tests"
    "--test=reedline_interactive_tests"
    "--test=vt_interactive_tests"
  ];

  meta = {
    description = "Bash/POSIX-compatible shell implemented in Rust";
    homepage = "https://github.com/reubeno/brush";
    changelog = "https://github.com/reubeno/brush/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "brush";
    platforms = lib.platforms.unix;
  };
})
