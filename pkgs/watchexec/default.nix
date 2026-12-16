{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "watchexec";
  version = "8.5.0";

  src = fetchFromGitHub {
    owner = "watchexec";
    repo = "watchexec";
    tag = "watchexec-v${finalAttrs.version}";
    hash = "sha256-q5Jt5ouSUay3nFJSQd4WwOZa7D6h70NTe/nxD0YCoro=";
  };

  cargoHash = "sha256-vRrs/40LsRt3RrQxJkYgzGKGn1Vfnk9RFlyLXrfP0eo=";

  nativeBuildInputs = [ installShellFiles ];

  env = lib.optionalAttrs stdenv.hostPlatform.isDarwin {
    NIX_LDFLAGS = "-framework AppKit";
  };

  checkFlags = [
    "--skip=help"
    "--skip=help_short"
  ];

  postPatch = ''
    rm .cargo/config.toml
  '';

  postInstall = ''
    installManPage doc/watchexec.1
    installShellCompletion --cmd watchexec \
      --bash completions/bash \
      --fish completions/fish \
      --zsh completions/zsh
  '';

  meta = {
    description = "Executes commands in response to file modifications";
    homepage = "https://watchexec.github.io/";
    license = with lib.licenses; [ asl20 ];
    mainProgram = "watchexec";
  };
})
