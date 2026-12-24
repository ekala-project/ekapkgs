# Auto-detect TUXEDO notebooks and enable their kernel drivers
{
  lib,
  config,
  ...
}:
let
  facterLib = import ./lib.nix lib;
  inherit (config.hardware.facter) report;
in
{
  options.hardware.facter.detected.tuxedo.enable = lib.mkEnableOption "Facter TUXEDO detection" // {
    default = facterLib.hasManufacturer "TUXEDO" report;
    defaultText = "hardware dependent";
  };

  config = lib.mkIf (config.hardware.facter.enable && config.hardware.facter.detected.tuxedo.enable) {
    hardware.tuxedo-drivers.enable = lib.mkDefault true;
  };
}
