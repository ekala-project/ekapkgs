{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  stdenv,
}:

buildGoModule (finalAttrs: {
  pname = "glow";
  version = "3.1.1";

  src = fetchFromGitHub {
    owner = "charmbracelet";
    repo = "glow";
    tag = "v${finalAttrs.version}";
    hash = "sha256-yt0ZDaeEI8FsaEoTYW1Yo9RcpLRDi/ol0sih1y5IFSM=";
  };

  vendorHash = "sha256-s9oteRuIhlDgDPt07jNYrrU+5hp1gMpo1Kg4jhbSNuE=";

  nativeBuildInputs = [ installShellFiles ];

  ldflags = [
    "-s"
    "-w"
    "-X=main.Version=${finalAttrs.version}"
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd glow \
      --bash <($out/bin/glow completion bash) \
      --fish <($out/bin/glow completion fish) \
      --zsh <($out/bin/glow completion zsh)
  '';

  meta = {
    description = "Render markdown on the CLI, with pizzazz";
    homepage = "https://github.com/charmbracelet/glow";
    changelog = "https://github.com/charmbracelet/glow/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "glow";
  };
})
