# System76 laptops and desktops: out-of-tree kernel modules, power daemon
# and firmware daemon
{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  inherit (lib)
    literalExpression
    mkOption
    mkEnableOption
    types
    mkIf
    mkMerge
    optional
    versionOlder
    ;
  cfg = config.hardware.system76;
  opt = options.hardware.system76;

  kpkgs = config.boot.kernelPackages;
  modules = [
    "system76"
    "system76-io"
  ]
  ++ (optional (versionOlder kpkgs.kernel.version "5.5") "system76-acpi");
  modulePackages = map (m: kpkgs.${m}) modules;
  moduleConfig = mkIf cfg.kernel-modules.enable {
    boot.extraModulePackages = modulePackages;

    boot.kernelModules = modules;

    services.udev.packages = modulePackages;
  };

  # TODO(ekaos): system76-firmware is not packaged yet. Until it is, the
  # firmware daemon is left out of enableAll and enabling it fails with an
  # assertion.
  hasFirmwarePkg = pkgs ? system76-firmware;
  firmwareConfig = mkIf cfg.firmware-daemon.enable (
    if hasFirmwarePkg then
      let
        firmware-pkg = pkgs.system76-firmware;
      in
      {
        # Make system76-firmware-cli usable by root from the command line.
        environment.systemPackages = [ firmware-pkg ];

        services.dbus.packages = [ firmware-pkg ];

        services.system76-firmware-daemon = {
          enable = true;
          description = "The System76 Firmware Daemon";
          command = "${firmware-pkg}/bin/system76-firmware-daemon";
          systemd.wantedBy = [ "multi-user.target" ];
        };
      }
    else
      {
        assertions = [
          {
            assertion = false;
            message = "hardware.system76.firmware-daemon needs the system76-firmware package, which ekapkgs does not provide yet.";
          }
        ];
      }
  );

  power-pkg = pkgs.system76-power;
  powerConfig = mkIf cfg.power-daemon.enable {
    # Make system76-power usable by root from the command line.
    environment.systemPackages = [ power-pkg ];

    services.dbus.packages = [ power-pkg ];

    services.system76-power = {
      enable = true;
      description = "System76 Power Daemon";
      command = "${power-pkg}/bin/system76-power";
      args = [ "daemon" ];
      systemd = {
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          Type = "dbus";
          BusName = "com.system76.PowerDaemon";
        };
      };
    };
  };

  # The daemons, in ekaos's cross-platform service interface
  serviceOptions = description: {
    enable = mkOption {
      type = types.bool;
      internal = true;
      default = false;
      description = "Whether to run the ${description} (set by hardware.system76).";
    };

    description = mkOption {
      type = types.str;
      internal = true;
      default = description;
      description = "Service description";
    };

    command = mkOption {
      type = types.str;
      internal = true;
      description = "Command to run (set automatically)";
    };

    args = mkOption {
      type = types.listOf types.str;
      internal = true;
      default = [ ];
      description = "Command arguments (set automatically)";
    };

    restartPolicy = mkOption {
      type = types.str;
      internal = true;
      default = "on-failure";
      description = "Restart policy";
    };

    systemd = mkOption {
      type = types.attrsOf types.anything;
      internal = true;
      default = { };
      description = "Systemd-specific options";
    };
  };
in
{
  options = {
    hardware.system76 = {
      enableAll = mkEnableOption "all recommended configuration for system76 systems";

      firmware-daemon.enable = mkOption {
        default = cfg.enableAll && hasFirmwarePkg;
        defaultText = literalExpression "config.${opt.enableAll}";
        example = true;
        description = "Whether to enable the system76 firmware daemon";
        type = types.bool;
      };

      kernel-modules.enable = mkOption {
        default = cfg.enableAll;
        defaultText = literalExpression "config.${opt.enableAll}";
        example = true;
        description = "Whether to make the system76 out-of-tree kernel modules available";
        type = types.bool;
      };

      power-daemon.enable = mkOption {
        default = cfg.enableAll;
        defaultText = literalExpression "config.${opt.enableAll}";
        example = true;
        description = "Whether to enable the system76 power daemon";
        type = types.bool;
      };
    };

    services.system76-power = serviceOptions "System76 Power Daemon";
    services.system76-firmware-daemon = serviceOptions "System76 Firmware Daemon";
  };

  config = mkMerge [
    moduleConfig
    firmwareConfig
    powerConfig
  ];
}
