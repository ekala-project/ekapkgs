{
  runCommand,
  signed,
  python3,
  desktop-file-utils,
  makeFontsConf,
  noto-fonts,
}:

runCommand "signed-smoke-test"
  {
    nativeBuildInputs = [
      python3
      desktop-file-utils
    ];
    env = {
      FONTCONFIG_FILE = makeFontsConf { fontDirectories = [ noto-fonts ]; };
    };
  }
  ''
    desktop-file-validate ${signed}/share/applications/signed.desktop
    # Run the upstream PDF round trips against the installed executable.
    mkdir build tests
    ln -s ${signed}/bin/signed build/signed
    cp ${signed.src}/tests/test_cli.py tests/
    python3 tests/test_cli.py -v
    touch "$out"
  ''
