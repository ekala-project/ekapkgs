# Auto-detect hybrid graphics (more than one GPU) and enable switcheroo-control
{
  lib,
  config,
  ...
}:
let
  inherit (config.hardware.facter) report;
  isBaremetal = config.hardware.facter.detected.virtualisation.none.enable;

  hasMultipleGpus = builtins.length (report.hardware.graphics_card or [ ]) > 1;
in
{
  options.hardware.facter.detected.graphics.hybrid.enable =
    lib.mkEnableOption "Facter hybrid graphics detection"
    // {
      default = hasMultipleGpus && isBaremetal;
      defaultText = "hardware dependent";
    };

  config =
    lib.mkIf (config.hardware.facter.enable && config.hardware.facter.detected.graphics.hybrid.enable)
      {
        services.switcherooControl.enable = lib.mkDefault true;
      };
}
