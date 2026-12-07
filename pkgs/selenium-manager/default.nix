{
  lib,
  fetchFromGitHub,
  rustPlatform,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage rec {
  pname = "selenium-manager";
  version = "4.54.0";

  src = fetchFromGitHub {
    owner = "SeleniumHQ";
    repo = "selenium";
    tag = "selenium-${version}";
    hash = "sha256-uJUDfB68bjEiykKMOGXPil2zE8QTG5XlDUA7rdRD0RE=";
  };

  sourceRoot = "${src.name}/rust";

  patches = [
    ./disable-telemetry.patch
  ];

  cargoHash = "sha256-yX3ZQF2AXHs4GgZ5CXwxfAgjleAOXh8s76961+WJZww=";

  # Most integration tests (tests/*.rs) download browsers and drivers or need
  # them installed, so only run the unit tests and the offline integration tests
  cargoTestFlags = [
    "--lib"
    "--test=cache_unit_tests"
    "--test=config_unit_tests"
    "--test=version_unit_tests"
    "--test=offline_tests"
  ];

  nativeCheckInputs = [ writableTmpDirAsHomeHook ];

  meta = {
    description = "Browser automation framework and ecosystem";
    homepage = "https://github.com/SeleniumHQ/selenium";
    license = lib.licenses.asl20;
    mainProgram = "selenium-manager";
    platforms = lib.platforms.all;
  };
}
