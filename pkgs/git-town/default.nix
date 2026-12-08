{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  gitMinimal,
  makeWrapper,
  writableTmpDirAsHomeHook,
}:

buildGoModule (finalAttrs: {
  pname = "git-town";
  version = "24.2.0";

  src = fetchFromGitHub {
    owner = "git-town";
    repo = "git-town";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tEFQZCvVREA2cGXLm7ctjJiqHECTcmOjgdLUuCSgQZY=";
  };

  vendorHash = null;

  nativeBuildInputs = [
    installShellFiles
    makeWrapper
  ];

  nativeCheckInputs = [
    gitMinimal
    writableTmpDirAsHomeHook
  ];

  # Run the unit tests (upstream's `make unit-all`, which installs git-town
  # first: some test helpers call the binary). main_test.go is the
  # Cucumber end-to-end suite (`make cukeall`): it drives the installed binary
  # through ~1400 feature files and expects upstream's CI setup; with the
  # binary on PATH, 43 of the first 516 scenarios still fail in the sandbox.
  preCheck = ''
    export PATH="$GOPATH/bin:$PATH"
    rm main_test.go
    # Mock binaries written by the test helpers use /usr/bin/env, which the
    # sandbox lacks.
    substituteInPlace internal/test/ostools/unix.go internal/test/subshell/test_runner.go \
      --replace-fail '#!/usr/bin/env bash' "#!$(command -v bash)"
  '';

  ldflags =
    let
      modulePath = "github.com/git-town/git-town/v${lib.versions.major finalAttrs.version}";
    in
    [
      "-s"
      "-w"
      "-X ${modulePath}/src/cmd.version=v${finalAttrs.version}"
      "-X ${modulePath}/src/cmd.buildDate=nix"
    ];

  postInstall =
    lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
      installShellCompletion --cmd git-town \
        --bash <($out/bin/git-town completions bash) \
        --fish <($out/bin/git-town completions fish) \
        --zsh <($out/bin/git-town completions zsh)
    ''
    + ''
      wrapProgram $out/bin/git-town --prefix PATH : ${lib.makeBinPath [ gitMinimal ]}
    '';

  meta = {
    description = "Generic, high-level git support for git-flow workflows";
    homepage = "https://www.git-town.com/";
    license = lib.licenses.mit;
    mainProgram = "git-town";
    platforms = lib.platforms.unix;
  };
})
