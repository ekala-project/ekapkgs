{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  meson,
  ninja,
  pkg-config,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "tomlplusplus";
  version = "3.5.1";

  src = fetchFromGitHub {
    owner = "marzer";
    repo = "tomlplusplus";
    tag = "v${finalAttrs.version}";
    hash = "sha256-I10kkBxE5h052ZN2MfZVguk23XCxO/vQCeDkEXAcpto=";
  };

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    ninja
    cmake
    pkg-config
  ];

  doCheck = false;

  mesonEntries = {
    build_tests = "${lib.boolToString finalAttrs.finalPackage.doCheck}";
    build_examples = true;
  };

  meta = {
    homepage = "https://github.com/marzer/tomlplusplus";
    description = "Header-only TOML config file parser and serializer for C++17";
    license = lib.licenses.mit;
    pkgConfigModules = [ "tomlplusplus" ];
    platforms = lib.platforms.unix;
  };
})
