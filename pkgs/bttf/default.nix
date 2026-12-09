{
  lib,
  fetchFromGitHub,
  rustPlatform,
  versionCheckHook,
  withLocaleSupport ? true,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "bttf";
  version = "0.2.0";

  src = fetchFromGitHub {
    owner = "BurntSushi";
    repo = "bttf";
    tag = finalAttrs.version;
    hash = "sha256-x1lr4cgv0v2USRxO4boo27JZ2RVs5K/pwtvrOYab6UQ=";
  };

  buildFeatures = lib.optional withLocaleSupport "locale";

  cargoHash = "sha256-gcHXs4ac+CO+ifZ2Yc4hViHAnpRKbbuT4TKrFdzyK0A=";

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Command line tool for datetime arithmetic, parsing, formatting and more (formerly biff)";
    homepage = "https://github.com/BurntSushi/bttf";
    changelog = "https://github.com/BurntSushi/bttf/blob/${finalAttrs.version}/CHANGELOG.md";
    license = [
      lib.licenses.mit
      lib.licenses.unlicense
    ];
    mainProgram = "bttf";
    platforms = lib.platforms.all;
  };
})
