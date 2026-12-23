# Auto-detect OnlyKey hardware security keys
{
  lib,
  config,
  ...
}:
let
  facterLib = import ./lib.nix lib;
  inherit (config.hardware.facter) report;
  isBaremetal = config.hardware.facter.detected.virtualisation.none.enable;
in
{
  options.hardware.facter.detected.onlykey.enable = lib.mkEnableOption "Facter OnlyKey detection" // {
    # OpenMoko-assigned id (1d50:60fc) used by OnlyKey
    default = isBaremetal && facterLib.hasUsbDevice [ "1d50:60fc" ] report;
    defaultText = "hardware dependent";
  };

  config =
    lib.mkIf (config.hardware.facter.enable && config.hardware.facter.detected.onlykey.enable)
      {
        hardware.onlykey.enable = lib.mkDefault true;
      };
}
