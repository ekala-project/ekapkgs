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
  version = "3.3.0";

  src = fetchFromGitHub {
    owner = "o2sh";
    repo = "onefetch";
    tag = finalAttrs.version;
    hash = "sha256-U4tbRxX4dW9dSqlQrUH3wAYYMqy4apsoGukgeJGmtww=";
  };

  cargoHash = "sha256-ucPXlCnvD/5vW9DQvSFUG72/3LQu8F+WKPgunbKa0/4=";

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
    platforms = lib.platforms.unix;
  };
})
