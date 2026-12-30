{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
}:

buildGoModule (finalAttrs: {
  pname = "doggo";
  version = "1.5.1";

  src = fetchFromGitHub {
    owner = "mr-karan";
    repo = "doggo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-yzMQYMuQ2wescfjaZk0Ft4V0GoYbHxpT/FBZXyRkbPE=";
  };

  vendorHash = "sha256-L1TNirp8cecWk8xpqG2n05/a9QHcdE0XqbuVn/VeLts=";

  nativeBuildInputs = [ installShellFiles ];

  subPackages = [ "cmd/doggo" ];

  ldflags = [
    "-s"
    "-X main.buildVersion=v${finalAttrs.version}"
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd doggo \
      --bash <($out/bin/doggo completions bash) \
      --fish <($out/bin/doggo completions fish) \
      --zsh <($out/bin/doggo completions zsh)
  '';

  meta = {
    homepage = "https://github.com/mr-karan/doggo";
    description = "Command-line DNS Client for Humans. Written in Golang";
    mainProgram = "doggo";
    longDescription = ''
      doggo is a modern command-line DNS client (like dig) written in Golang.
      It outputs information in a neat concise manner and supports protocols like DoH, DoT, DoQ, and DNSCrypt as well
    '';
    license = lib.licenses.gpl3Only;
  };
})
