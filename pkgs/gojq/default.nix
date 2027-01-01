{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
}:

buildGoModule (finalAttrs: {
  pname = "gojq";
  version = "0.12.22";

  src = fetchFromGitHub {
    owner = "itchyny";
    repo = "gojq";
    tag = "v${finalAttrs.version}";
    hash = "sha256-nfJwlm+tVK3MD4w06r5FMx8JBVNM/6PYO6e1H4r8vpE=";
  };

  vendorHash = "sha256-sb6FOZ8Yp15d1V/EwpteH0seLZAlRguVX+8DRX+3noI=";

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
