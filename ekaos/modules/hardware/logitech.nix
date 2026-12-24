# Logitech wireless receivers (Unifying, Bolt, Lightspeed, Nano) and
# G15-style LCD keyboards
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.hardware.logitech;

  vendor = "046d";

  daemon = "g15daemon";
in
{
  imports = [
    (lib.mkRenamedOptionModule
      [ "hardware" "logitech" "enable" ]
      [ "hardware" "logitech" "wireless" "enable" ]
    )
    # TODO(ekaos): rename hardware.logitech.wireless.enableGraphical to
    # programs.solaar.enable once that module is ported
  ];

  options.hardware.logitech = {
    lcd = {
      enable = lib.mkEnableOption "support for Logitech LCD Devices";

      startWhenNeeded = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Only run the service when an actual supported device is plugged.
        '';
      };

      devices = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [
          "0a07"
          "c222"
          "c225"
          "c227"
          "c251"
        ];
        description = ''
          List of USB device ids supported by g15daemon.

          You most likely do not need to change this.
        '';
      };
    };

    wireless = {
      enable = lib.mkEnableOption "support for Logitech Wireless Devices";
    };
  };

  # The g15daemon service, in ekaos's cross-platform service interface
  options.services.${daemon} = {
    enable = lib.mkOption {
      type = lib.types.bool;
      internal = true;
      default = false;
      description = "Whether to run g15daemon (set by hardware.logitech.lcd).";
    };

    description = lib.mkOption {
      type = lib.types.str;
      internal = true;
      default = "Logitech LCD Support Daemon";
      description = "Service description";
    };

    command = lib.mkOption {
      type = lib.types.str;
      internal = true;
      description = "Command to run (set automatically)";
    };

    restartPolicy = lib.mkOption {
      type = lib.types.str;
      internal = true;
      default = "on-failure";
      description = "Restart policy";
    };

    systemd = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      internal = true;
      default = { };
      description = "Systemd-specific options";
    };
  };

  config = lib.mkIf (cfg.wireless.enable || cfg.lcd.enable) {
    environment.systemPackages = lib.optional cfg.wireless.enable pkgs.ltunify;

    services.udev = {
      # ltunify and solaar both provide udev rules but the most up-to-date have been split
      # out into a dedicated derivation
      packages =
        lib.optional cfg.wireless.enable pkgs.logitech-udev-rules
        ++ lib.optional cfg.lcd.enable pkgs.g15daemon;

      extraRules = lib.mkIf cfg.lcd.enable (
        ''
          # ekaos: hardware.logitech.lcd
        ''
        + lib.concatMapStringsSep "\n" (
          dev:
          ''ACTION=="add", SUBSYSTEMS=="usb", ATTRS{idVendor}=="${vendor}", ATTRS{idProduct}=="${dev}", TAG+="systemd", ENV{SYSTEMD_WANTS}+="${daemon}.service"''
        ) cfg.lcd.devices
      );
    };

    services.${daemon} = lib.mkIf cfg.lcd.enable {
      enable = true;
      command = "${pkgs.g15daemon}/bin/g15daemon";
      systemd = {
        # Started by the udev rule above when a device is plugged in
        wantedBy = lib.optional (!cfg.lcd.startWhenNeeded) "multi-user.target";
        unitConfig.Documentation = "man:g15daemon(1)";
        serviceConfig = {
          Type = "forking";
          # patched to write /run/g15daemon/g15daemon.pid instead of
          # /run/g15daemon.pid so systemd will do the cleanup for us.
          PIDFile = "/run/${daemon}/g15daemon.pid";
          PrivateTmp = true;
          PrivateNetwork = true;
          ProtectHome = "tmpfs";
          ProtectSystem = "full"; # strict doesn't work
          RuntimeDirectory = daemon;
        };
      };
    };
  };
}
