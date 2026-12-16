{
  lib,
  fetchFromGitHub,
  rustPlatform,
  writableTmpDirAsHomeHook,
}:

rustPlatform.buildRustPackage rec {
  pname = "selenium-manager";
  version = "4.55.0";

  src = fetchFromGitHub {
    owner = "SeleniumHQ";
    repo = "selenium";
    tag = "selenium-${version}";
    hash = "sha256-YMkOLMkX6+1AnNRJx0BNNc6sLd7H1n1OdZZjeWWb2Rs=";
  };

  sourceRoot = "${src.name}/rust";

  patches = [
    ./disable-telemetry.patch
  ];

  cargoHash = "sha256-VlQ7f8bvcuzVZ61KRN3GXWViGhoKLmKg1KoHUdBg3Ic=";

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
