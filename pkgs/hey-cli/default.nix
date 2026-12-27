{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  versionCheckHook,
}:

buildGoModule (finalAttrs: {
  pname = "hey-cli";
  version = "1.15.0";

  src = fetchFromGitHub {
    owner = "basecamp";
    repo = "hey-cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hpTyNu+VxrjjZxrDgkDLU8EBOQcSWueT9Hi74m6UFwE=";
  };

  vendorHash = "sha256-UiD4Zu2i8CuuW+zTqr5ZLtyhQh0ZRGBaTSgZrkZVzx0=";

  env.CGO_ENABLED = 0;

  subPackages = [ "cmd/hey" ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/basecamp/hey-cli/internal/version.Version=${finalAttrs.version}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  doCheck = true;

  checkPhase = ''
    runHook preCheck
    go test -p "$NIX_BUILD_CORES" ./internal/{mail,output,version}
    runHook postCheck
  '';

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd hey \
      --bash <($out/bin/hey shell-completion generate bash) \
      --fish <($out/bin/hey shell-completion generate fish) \
      --zsh <($out/bin/hey shell-completion generate zsh)
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  versionCheckProgramArg = "--version";

  meta = {
    description = "CLI for HEY email";
    homepage = "https://github.com/basecamp/hey-cli";
    changelog = "https://github.com/basecamp/hey-cli/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    mainProgram = "hey";
  };
})
