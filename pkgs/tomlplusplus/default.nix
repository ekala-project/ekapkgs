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
  version = "3.5.3";

  src = fetchFromGitHub {
    owner = "marzer";
    repo = "tomlplusplus";
    tag = "v${finalAttrs.version}";
    hash = "sha256-kGHGDiYEHq9CmekZv8XniIR91yOwiNUXk3Ag10VDSLk=";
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
