{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  less,
  more,
}:

buildGoModule (finalAttrs: {
  pname = "jira-cli-go";
  version = "1.8.0";

  src = fetchFromGitHub {
    owner = "ankitpokhrel";
    repo = "jira-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xgHywVzEUsvRYRQ4ZPSk7qr2hi8qaN1DYm5bTUOQ0fc=";
  };

  vendorHash = "sha256-ahBc8LTs2kol6BtQYuDXU6qa3hDzrB8Cnlr2aDXEsbc=";

  nativeBuildInputs = [ installShellFiles ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/ankitpokhrel/jira-cli/internal/version.GitCommit=${finalAttrs.src.rev}"
    "-X github.com/ankitpokhrel/jira-cli/internal/version.SourceDateEpoch=0"
    "-X github.com/ankitpokhrel/jira-cli/internal/version.Version=${finalAttrs.version}"
  ];

  postInstall = ''
    installShellCompletion --cmd jira \
      --bash <($out/bin/jira completion bash) \
      --fish <($out/bin/jira completion fish) \
      --zsh <($out/bin/jira completion zsh)

    $out/bin/jira man --generate --output man
    installManPage man/*
  '';

  nativeCheckInputs = [
    less
    more
  ];

  meta = {
    description = "Feature-rich interactive Jira command line";
    homepage = "https://github.com/ankitpokhrel/jira-cli";
    changelog = "https://github.com/ankitpokhrel/jira-cli/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "jira";
  };
})
