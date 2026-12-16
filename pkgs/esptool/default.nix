{
  lib,
  fetchFromGitHub,
  python3Packages,
  installShellFiles,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "esptool";
  version = "5.7.0";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "espressif";
    repo = "esptool";
    tag = "v${finalAttrs.version}";
    hash = "sha256-SE4BPR2iNk/KwbRcdtdmNZKbmk9RUw5MVvPpRVNSU0A=";
  };

  build-system = with python3Packages; [
    setuptools
  ];

  dependencies =
    with python3Packages;
    [
      bitstring
      click
      cryptography
      esp-pylib
      intelhex
      pyserial
      pyyaml
      reedsolo
      rich-click
    ]
    ++ esp-pylib.optional-dependencies.cli
    ++ esp-pylib.optional-dependencies.ide
    ++ esp-pylib.optional-dependencies.serial;

  nativeBuildInputs = [
    installShellFiles
  ];

  postInstall = ''
    rm -v $out/bin/*.py

    installShellCompletion --cmd esptool \
      --bash <(_ESPTOOL_COMPLETE=bash_source $out/bin/esptool) \
      --zsh <(_ESPTOOL_COMPLETE=zsh_source $out/bin/esptool) \
      --fish <(_ESPTOOL_COMPLETE=fish_source $out/bin/esptool)
  '';

  meta = {
    description = "ESP8266 and ESP32 serial bootloader utility";
    homepage = "https://github.com/espressif/esptool";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    mainProgram = "esptool";
  };
})
