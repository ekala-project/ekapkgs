{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  coreutils,
  nodejs,
  bashInteractive,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "usage";
  version = "7.5.0";

  src = fetchFromGitHub {
    owner = "jdx";
    repo = "usage";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sH8LJXFL82/6vZ/sTP8C+mTifFhAa6wnw69OFow8k1w=";
  };

  cargoHash = "sha256-4vWzaV+t7ilqcGWlRuK7AoZ2hWu+hO6v0ccEMAatL3A=";

  nativeBuildInputs = [ installShellFiles ];

  # Only test the CLI: the rest of the workspace (benchmark gates, shadow
  # ports of mise/starship/..., conformance suites) compares against external
  # tools that are not available here, and usage-lib's unit tests only build
  # with features the workspace enables elsewhere
  cargoTestFlags = [ "--package=usage-cli" ];

  nativeCheckInputs = [
    # tests/examples.rs runs `usage exec node ...`
    nodejs
    # the bash completion tests need the `complete` builtin
    bashInteractive
  ];

  # the example scripts and test scripts run through /usr/bin/env, which the
  # sandbox does not have, and their `env -S usage bash` shebangs need the
  # freshly built usage on PATH
  preCheck = ''
    sed -i 's|/usr/bin/env|${coreutils}/bin/env|' examples/*.sh cli/tests/*.rs
    export PATH="$(echo "$PWD"/target/*/release):$PATH"
  '';

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd usage \
      --bash <($out/bin/usage --completions bash) \
      --fish <($out/bin/usage --completions fish) \
      --zsh <($out/bin/usage --completions zsh)
  '';

  meta = {
    homepage = "https://usage.jdx.dev";
    description = "Specification for CLIs";
    changelog = "https://github.com/jdx/usage/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "usage";
    platforms = lib.platforms.unix;
  };
})
