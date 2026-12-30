# udev rules and hwdb aggregation
#
# Provides services.udev.packages for collecting udev rules and hwdb
# entries from packages. Packages listed here will have their rules from
#   «pkg»/etc/udev/rules.d and «pkg»/lib/udev/rules.d
# installed into the system, and their hwdb files from
#   «pkg»/etc/udev/hwdb.d and «pkg»/lib/udev/hwdb.d
# compiled (together with udev's own hwdb) into /etc/udev/hwdb.bin.
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.udev;

  # The udev implementation in use; systemd-udevd is the only udev daemon
  # ekaos currently runs.
  udev = config.systemd.package;

  # Use the target systemd-hwdb when executable on the build host; when
  # cross-compiling, build a native systemdMinimal with hwdb enabled.
  hwdbTool =
    if pkgs.stdenv.buildPlatform.canExecute pkgs.stdenv.hostPlatform then
      udev
    else
      pkgs.buildPackages.systemdMinimal.override { withHwdb = true; };

  # Combine udev rules from all listed packages into a single directory
  combinedRules = pkgs.runCommand "udev-rules" { preferLocalBuild = true; } ''
    mkdir -p $out/etc/udev/rules.d

    ${concatMapStrings (pkg: ''
      if [ -d "${pkg}/etc/udev/rules.d" ]; then
        for f in "${pkg}"/etc/udev/rules.d/*; do
          [ -e "$f" ] && ln -sf "$f" "$out/etc/udev/rules.d/$(basename "$f")"
        done
      fi
      if [ -d "${pkg}/lib/udev/rules.d" ]; then
        for f in "${pkg}"/lib/udev/rules.d/*; do
          [ -e "$f" ] && ln -sf "$f" "$out/etc/udev/rules.d/$(basename "$f")"
        done
      fi
    '') cfg.packages}

    ${optionalString (cfg.extraRules != "") ''
      cat > $out/etc/udev/rules.d/99-local.rules <<'RULES'
      ${cfg.extraRules}
      RULES
    ''}
  '';

  extraHwdbFile = pkgs.writeTextFile {
    name = "extra-hwdb-file";
    text = cfg.extraHwdb;
    destination = "/etc/udev/hwdb.d/99-local.hwdb";
  };

  hwdbPackages = [ udev ] ++ cfg.packages ++ optional (cfg.extraHwdb != "") extraHwdbFile;

  # Compile all hwdb.d sources into a binary database, as NixOS does
  hwdbBin =
    pkgs.runCommand "hwdb.bin"
      {
        preferLocalBuild = true;
        allowSubstitutes = false;
      }
      ''
        mkdir -p etc/udev/hwdb.d
        for i in ${concatStringsSep " " (unique (map toString hwdbPackages))}; do
          echo "Adding hwdb files for package $i"
          for j in $i/{etc,lib}/udev/hwdb.d/*; do
            [ -e "$j" ] || continue
            # Copy, not symlink: --root below chases links within the root.
            cp "$j" etc/udev/hwdb.d/$(basename "$j")
          done
        done

        echo "Generating hwdb database..."
        # systemd-hwdb update does not return an error code on parse errors
        res="$(${hwdbTool}/bin/systemd-hwdb --root=$(pwd) update 2>&1)"
        echo "$res"
        [ -z "$(echo "$res" | grep -E '^Error')" ]
        mv etc/udev/hwdb.bin $out
      '';
in

{
  options.services.udev = {
    packages = mkOption {
      type = types.listOf types.path;
      default = [ ];
      description = ''
        List of packages containing udev rules and hwdb files.
        All files found in «pkg»/etc/udev/rules.d and
        «pkg»/lib/udev/rules.d will be included, and all files in
        «pkg»/etc/udev/hwdb.d and «pkg»/lib/udev/hwdb.d are compiled
        into /etc/udev/hwdb.bin.
      '';
    };

    extraRules = mkOption {
      type = types.lines;
      default = "";
      description = "Additional udev rules to install.";
    };

    extraHwdb = mkOption {
      type = types.lines;
      default = "";
      example = ''
        evdev:input:b0003v05AFp8277*
          KEYBOARD_KEY_70039=leftalt
          KEYBOARD_KEY_700e2=leftctrl
      '';
      description = ''
        Additional {command}`hwdb` entries. They are written into
        {file}`99-local.hwdb`, so they are read after all other files.
      '';
    };
  };

  config = mkMerge [
    (mkIf (cfg.packages != [ ] || cfg.extraRules != "") {
      environment.etc."udev/rules.d".source = "${combinedRules}/etc/udev/rules.d";
    })

    # systemd-udevd reads /etc/udev/hwdb.bin; the systemd package ships only
    # hwdb.d sources, so the database must be generated for any udev system.
    (mkIf (config.serviceManager.systemd.enable || cfg.packages != [ ] || cfg.extraHwdb != "") {
      environment.etc."udev/hwdb.bin".source = hwdbBin;
    })
  ];
}
