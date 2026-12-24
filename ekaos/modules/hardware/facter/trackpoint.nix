# Auto-enable TrackPoint on ThinkPad systems
{
  lib,
  config,
  ...
}:
let
  inherit (config.hardware.facter) report;
  facterLib = import ./lib.nix lib;

  # Detect ThinkPad by SMBIOS system product name
  isThinkPad = facterLib.isThinkPad report;
in
{
  options.hardware.facter.detected.trackpoint.enable =
    lib.mkEnableOption "Facter TrackPoint detection"
    // {
      default = isThinkPad;
      defaultText = "hardware dependent";
    };

  config =
    lib.mkIf (config.hardware.facter.enable && config.hardware.facter.detected.trackpoint.enable)
      {
        hardware.trackpoint.enable = lib.mkDefault true;
        hardware.trackpoint.emulateWheel = lib.mkDefault true;
      };
}
