{
  lib,
  rustPlatform,
  fetchFromGitHub,
  cmake,
  installShellFiles,
  pkg-config,
  zstd,
  stdenv,
  gitMinimal,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "onefetch";
  version = "3.5.0";

  src = fetchFromGitHub {
    owner = "o2sh";
    repo = "onefetch";
    tag = finalAttrs.version;
    hash = "sha256-zzlW1rHeKdvLOgdmoQMelN+iaqc+GA+gRngmFNyCRqA=";
  };

  cargoHash = "sha256-9Mslt1VebQ2btC/Lfv2Kq+/mPifUI4tgkD8t4ZSUbCE=";

  # link against system zstd via pkg-config
  env.ZSTD_SYS_USE_PKG_CONFIG = true;

  nativeBuildInputs = [
    cmake
    installShellFiles
    pkg-config
  ];

  buildInputs = [
    zstd
  ];

  nativeCheckInputs = [
    gitMinimal
  ];

  preCheck = ''
    git init
    git config user.name nixbld
    git config user.email nixbld@example.com
    git add .
    git commit -m test
  '';

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd onefetch \
      --bash <($out/bin/onefetch --generate bash) \
      --fish <($out/bin/onefetch --generate fish) \
      --zsh <($out/bin/onefetch --generate zsh)
  '';

  meta = {
    description = "Git repository summary on your terminal";
    homepage = "https://github.com/o2sh/onefetch";
    changelog = "https://github.com/o2sh/onefetch/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.mit;
    mainProgram = "onefetch";
  };
})
