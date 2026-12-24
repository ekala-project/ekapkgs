# Run: $(nix-build ekaos/modules/hardware/facter/fingerprint/update.nix)/bin/update-fprint-devices
{
  pkgs ? import ../../../../.. { config.aliases.nixpkgs = false; },
}:
let
  inherit (pkgs) lib;
  fprint-supported-devices = pkgs.libfprint.overrideAttrs (old: {
    nativeBuildInputs = old.nativeBuildInputs or [ ] ++ [
      pkgs.jq
      pkgs.gawk
    ];
    buildPhase = ''
      ninja libfprint/fprint-list-supported-devices
    '';
    outputs = [ "out" ];
    installPhase = ''
      ./libfprint/fprint-list-supported-devices | \
        grep -o -E '(\b[0-9a-fA-F]{4}:[0-9a-fA-F]{4}\b)' | \
        awk '{print toupper($0)}' | \
        jq -S -R -s 'split("\n") | map(select(. != "")) | map({key: ., value: true}) | from_entries' > $out
    '';
    # we cannot disable doInstallcheck because than we are missing nativeCheckInputs dependencies
    installCheckPhase = "";
  });
in
pkgs.writeShellScriptBin "update-fprint-devices" ''
  export PATH=${
    lib.makeBinPath [
      pkgs.coreutils
      pkgs.git
    ]
  }:$PATH
  set -euo pipefail
  root="$(git rev-parse --show-toplevel)"
  target="$root/ekaos/modules/hardware/facter/fingerprint/devices.json"
  cp ${fprint-supported-devices} "$target"
  chmod 644 "$target"
  echo "Updated $target"
''
