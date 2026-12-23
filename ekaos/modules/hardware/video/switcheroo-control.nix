# switcheroo-control — D-Bus service exposing dual-GPU (hybrid graphics) setups
{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.services.switcherooControl;
in
{
  options.services.switcherooControl = {
    enable = lib.mkEnableOption "switcheroo-control, a D-Bus service to check the availability of dual-GPU";
    package = lib.mkPackageOption pkgs "switcheroo-control" { };
  };

  config = lib.mkIf cfg.enable {
    services.dbus.packages = [ cfg.package ];
    # Tags discrete GPUs so the daemon can tell them apart
    # TODO(ekaos): install its etc/udev/hwdb.d entries once ekaos has hwdb
    # support (only needed for some Intel discrete GPUs)
    services.udev.packages = [ cfg.package ];
    environment.systemPackages = [ cfg.package ];
    systemd = {
      packages = [ cfg.package ];
      targets.multi-user.wants = [ "switcheroo-control.service" ];
    };
  };
}
