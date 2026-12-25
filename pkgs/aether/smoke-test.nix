{
  runCommand,
  aether,
  desktop-file-utils,
}:
runCommand "aether-smoke-test"
  {
    nativeBuildInputs = [
      aether
      desktop-file-utils
    ];
  }
  ''
    export HOME="$TMPDIR/home"
    mkdir -p "$HOME"
    desktop-file-validate ${aether}/share/applications/*.desktop
    test -s ${aether}/share/licenses/aether/LICENSE
    aether --generate ${aether}/share/icons/hicolor/512x512/apps/aether.png --no-apply --output "$PWD/theme"
    test "$(grep -Ec '^color[0-9]+ = "#[0-9a-fA-F]{6}"$' theme/colors.toml)" = 16
    grep -Eq '^background = "#[0-9a-fA-F]{6}"$' theme/colors.toml
    if aether upgrade >upgrade.log 2>&1; then exit 1; fi
    grep -F 'To update it, run: Nix' upgrade.log
    touch "$out"
  ''
