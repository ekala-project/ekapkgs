# udev rules for libjaylink-supported devices
# Ported from nixpkgs/nixos/modules/hardware/libjaylink.nix
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.hardware.libjaylink;
in
{
  options.hardware.libjaylink = {
    enable = lib.mkEnableOption ''
      udev rules for devices supported by libjaylink.
      Add users to the `jlink` group in order to grant
      them access
    '';
    package = lib.mkPackageOption pkgs "libjaylink" { };
  };

  config = lib.mkIf cfg.enable {
    users.groups.jlink.gid = lib.mkDefault config.ids.gids.jlink;
    services.udev.packages = [ cfg.package ];
  };
}
