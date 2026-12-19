{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "typos";
  version = "5.0.8";

  src = fetchFromGitHub {
    owner = "crate-ci";
    repo = "typos";
    tag = "varcon-core-v${finalAttrs.version}";
    hash = "sha256-KXg8g7IbP1jS9Cw5AOcDXmQU4dgkS9QRu25x3l/4MnE=";
  };

  cargoHash = "sha256-bCTjUixGRHUC7yXKXL5axRLm+Q+vEy3g+dkPjhbs6K8=";

  preCheck = ''
    export LC_ALL=C.UTF-8
  '';

  postCheck = ''
    unset LC_ALL
  '';

  doInstallCheck = true;

  meta = {
    description = "Source code spell checker";
    mainProgram = "typos";
    homepage = "https://github.com/crate-ci/typos";
    changelog = "https://github.com/crate-ci/typos/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = with lib.licenses; [
      asl20 # or
      mit
    ];
    platforms = lib.platforms.unix;
  };
})
