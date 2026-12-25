{
  runCommand,
  gliff,
  desktop-file-utils,
}:
runCommand "gliff-smoke-test"
  {
    nativeBuildInputs = [
      gliff
      desktop-file-utils
    ];
  }
  ''
    desktop-file-validate ${gliff}/share/applications/gliff.desktop
    gliff --version | grep -F 'gliff ${gliff.version}'
    gliff-server --version | grep -F 'gliff-server ${gliff.version}'
    # Exercise both ends of the H.264 codec with synthetic frames, no host session.
    gliff-probe --video cpu roundtrip --frames 5
    touch "$out"
  ''
