{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  writableTmpDirAsHomeHook,
}:

buildGoModule (finalAttrs: {
  pname = "gowall";
  version = "0.2.5";

  src = fetchFromGitHub {
    owner = "Achno";
    repo = "gowall";
    tag = "v${finalAttrs.version}";
    hash = "sha256-jyYPct1DiGs7lLfcSmANXQtJYBZQHbNxs8f3PAFl5Zs=";
  };

  vendorHash = "sha256-GoOz6S0l0Wllmwg6snOIORL/3GmycIHyjsPEzCrgvJo=";

  nativeBuildInputs = [
    installShellFiles
    # using writableTmpDirAsHomeHook to prevent issues when creating config dir for shell completions
    writableTmpDirAsHomeHook
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd gowall \
      --bash <($out/bin/gowall completion bash) \
      --fish <($out/bin/gowall completion fish) \
      --zsh <($out/bin/gowall completion zsh)
  '';

  meta = {
    changelog = "https://github.com/Achno/gowall/releases/tag/v${finalAttrs.version}";
    description = "Tool to convert a Wallpaper's color scheme / palette";
    homepage = "https://github.com/Achno/gowall";
    license = lib.licenses.mit;
    mainProgram = "gowall";
  };
})
