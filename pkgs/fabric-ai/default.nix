{
  lib,
  runtimeShell,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
}:

buildGoModule (finalAttrs: {
  pname = "fabric-ai";
  version = "1.4.699";

  src = fetchFromGitHub {
    owner = "danielmiessler";
    repo = "fabric";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rxAjUIIRcpQD5lq7HRjemSHVXJnG43pIan9un14WL8s=";
  };

  vendorHash = "sha256-zDXzH/zXa3GwsIpnk05RPD2NTYpIJO+V/U0xmBEfv7Q=";

  # Fabric introduced plugin tests that fail in the nix build sandbox.

  ldflags = [
    "-s"
    "-w"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall = ''
    installShellCompletion \
      --bash ./completions/fabric.bash \
      --zsh ./completions/_fabric \
      --fish ./completions/fabric.fish
  '';

  # tests write scripts with /bin/bash and /usr/bin/env shebangs, which do not exist in the sandbox
  preCheck = ''
    grep -rlE '#!(/bin/bash|/usr/bin/env bash)' --include='*_test.go' . \
      | xargs -r sed -i -E 's@#!(/bin/bash|/usr/bin/env bash)@#!${runtimeShell}@'
  '';

  meta = {
    description = "Fabric is an open-source framework for augmenting humans using AI. It provides a modular framework for solving specific problems using a crowdsourced set of AI prompts that can be used anywhere";
    homepage = "https://github.com/danielmiessler/fabric";
    license = lib.licenses.mit;
    mainProgram = "fabric";
  };
})
