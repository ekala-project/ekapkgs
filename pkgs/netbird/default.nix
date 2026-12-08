{
  lib,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
}:

buildGoModule (finalAttrs: {
  pname = "netbird";
  version = "0.84.1";

  src = fetchFromGitHub {
    owner = "netbirdio";
    repo = "netbird";
    tag = "v${finalAttrs.version}";
    hash = "sha256-M1ATAwUM9JAXXzX8zjlfOs4r7cIto287rXYOgoWnxkM=";
  };

  proxyVendor = true;

  vendorHash = "sha256-PVwfCc3U3Px1IYafpkoC9GRdurwFlysmokO7IQWxbiE=";

  nativeBuildInputs = [
    installShellFiles
  ];

  subPackages = [ "client" ];

  tags = [ "production" ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/netbirdio/netbird/version.version=${finalAttrs.version}"
    "-X main.builtBy=nix"
  ];

  postPatch = ''
    substituteInPlace client/cmd/root.go \
      --replace-fail 'unix:///var/run/netbird.sock' 'unix:///var/run/netbird/sock'
    substituteInPlace client/ui/grpc.go \
      --replace-fail 'unix:///var/run/netbird.sock' 'unix:///var/run/netbird/sock'
  '';

  postInstall = ''
    mv $out/bin/client $out/bin/netbird
    installShellCompletion --cmd netbird \
      --bash <($out/bin/netbird completion bash) \
      --fish <($out/bin/netbird completion fish) \
      --zsh <($out/bin/netbird completion zsh)
  '';

  meta = {
    homepage = "https://netbird.io";
    description = "Connect your devices into a single secure private WireGuard-based mesh network";
    license = lib.licenses.bsd3;
    mainProgram = "netbird";
    platforms = lib.platforms.unix;
  };
})
