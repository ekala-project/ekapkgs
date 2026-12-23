# Auto-detect HackRF software defined radios
{
  lib,
  config,
  ...
}:
let
  facterLib = import ./lib.nix lib;
  inherit (config.hardware.facter) report;
  isBaremetal = config.hardware.facter.detected.virtualisation.none.enable;

  # From hackrf's 53-hackrf.rules
  devices = [
    "1d50:6089" # HackRF One
    "1d50:604b" # HackRF Jawbreaker
    "1d50:cc15" # rad1o
  ];
in
{
  options.hardware.facter.detected.hackrf.enable = lib.mkEnableOption "Facter HackRF detection" // {
    default = isBaremetal && facterLib.hasUsbDevice devices report;
    defaultText = "hardware dependent";
  };

  config = lib.mkIf (config.hardware.facter.enable && config.hardware.facter.detected.hackrf.enable) {
    hardware.hackrf.enable = lib.mkDefault true;
  };
}
