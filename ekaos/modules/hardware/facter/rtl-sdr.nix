# Auto-detect RTL-SDR dongles
{
  lib,
  config,
  ...
}:
let
  facterLib = import ./lib.nix lib;
  inherit (config.hardware.facter) report;
  isBaremetal = config.hardware.facter.detected.virtualisation.none.enable;

  # Realtek's own RTL2832U ids, used by the dedicated SDR dongles (RTL-SDR
  # Blog, Nooelec, ...). The rebranded DVB-T sticks rtl-sdr also supports
  # are left out: enabling rtl-sdr blacklists the DVB driver they are more
  # often bought for.
  devices = [
    "0bda:2832"
    "0bda:2838"
  ];
in
{
  options.hardware.facter.detected.rtl-sdr.enable = lib.mkEnableOption "Facter RTL-SDR detection" // {
    default = isBaremetal && facterLib.hasUsbDevice devices report;
    defaultText = "hardware dependent";
  };

  config =
    lib.mkIf (config.hardware.facter.enable && config.hardware.facter.detected.rtl-sdr.enable)
      {
        hardware.rtl-sdr.enable = lib.mkDefault true;
      };
}
