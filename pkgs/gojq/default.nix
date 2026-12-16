{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
}:

buildGoModule (finalAttrs: {
  pname = "gojq";
  version = "0.12.21";

  src = fetchFromGitHub {
    owner = "itchyny";
    repo = "gojq";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Kvp+QRe1Bl8cAgmweqyCP3Ydjah5tCmH2VoN9/yqHrA=";
  };

  vendorHash = "sha256-/Grt8GUozoYu6GiVzHweyNmfnEmMoI+MrcSBw4hd5oI=";

  ldflags = [
    "-s"
    "-w"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall = ''
    installShellCompletion --cmd gojq --zsh _gojq
  '';

  meta = {
    description = "Pure Go implementation of jq";
    homepage = "https://github.com/itchyny/gojq";
    changelog = "https://github.com/itchyny/gojq/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "gojq";
  };
})
