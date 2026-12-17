{
  lib,
  rustPlatform,
  fetchFromGitHub,
  installShellFiles,
  pkg-config,
  oniguruma,
  stdenv,
  git,
  zlib,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "delta";
  version = "0.24.0";

  src = fetchFromGitHub {
    owner = "dandavison";
    repo = "delta";
    tag = finalAttrs.version;
    hash = "sha256-tciWJMIpaGKJxe2BuX+ShaIbuoWif2FnOn6k0qZLiW4=";
  };

  cargoHash = "sha256-2gniLNM9goN1zK9RzhqoXNH58rTCSagwiXwg+weWF54=";

  nativeBuildInputs = [
    installShellFiles
    pkg-config
  ];

  buildInputs = [
    oniguruma
  ]
  ++ lib.optionals stdenv.hostPlatform.isDarwin [
    zlib
  ];

  nativeCheckInputs = [ git ];

  env = {
    RUSTONIG_SYSTEM_LIBONIG = true;
  };

  postInstall = ''
    installShellCompletion --cmd delta \
      --bash <($out/bin/delta --generate-completion bash) \
      --fish <($out/bin/delta --generate-completion zsh) \
      --zsh <($out/bin/delta --generate-completion fish)
  '';

  dontUseCargoParallelTests = true;

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    "--skip=test_diff_real_files"
  ];

  meta = {
    homepage = "https://github.com/dandavison/delta";
    description = "Syntax-highlighting pager for git";
    changelog = "https://github.com/dandavison/delta/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "delta";
  };
})
