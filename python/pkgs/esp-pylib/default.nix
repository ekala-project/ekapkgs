{
  lib,
  buildPythonPackage,
  fetchFromGitHub,
  setuptools,
  rich,
  click,
  rich-click,
  websockets,
  pyserial,
}:

# Shared helpers for Espressif's Python tools (required by esptool >= 5.4)
buildPythonPackage (finalAttrs: {
  pname = "esp-pylib";
  version = "1.2.1";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "espressif";
    repo = "esp-pylib";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TsICch+nrWgQdzlNJjPEpvsGn+OuFxhgOAUHdAxNNYw=";
  };

  build-system = [ setuptools ];

  dependencies = [ rich ];

  optional-dependencies = {
    cli = [
      click
      rich-click
    ];
    ide = [ websockets ];
    serial = [ pyserial ];
  };

  pythonImportsCheck = [ "esp_pylib" ];

  meta = {
    description = "Logging, utils and constants for Espressif Systems' Python projects";
    homepage = "https://github.com/espressif/esp-pylib";
    changelog = "https://github.com/espressif/esp-pylib/blob/${finalAttrs.src.tag}/CHANGELOG.md";
    license = lib.licenses.asl20;
  };
})
