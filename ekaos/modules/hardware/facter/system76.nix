# Auto-detect System76 machines and enable their drivers and daemons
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
  options.hardware.facter.detected.system76.enable =
    lib.mkEnableOption "Facter System76 detection"
    // {
      default = facterLib.hasManufacturer "System76" report;
      defaultText = "hardware dependent";
    };

  config =
    lib.mkIf (config.hardware.facter.enable && config.hardware.facter.detected.system76.enable)
      {
        hardware.system76.enableAll = lib.mkDefault true;
      };
}
