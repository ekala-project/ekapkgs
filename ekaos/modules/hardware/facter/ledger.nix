# Auto-detect Ledger hardware wallets
{
  lib,
  config,
  ...
}:
let
  facterLib = import ./lib.nix lib;
  inherit (config.hardware.facter) report;
  isBaremetal = config.hardware.facter.detected.virtualisation.none.enable;

  # Ledger SAS (0x2c97): Blue, Nano S/S Plus/X, Stax, ...
  hasLedger = facterLib.hasUsbVendor 11415 report;
  # HW.1 and the original Nano, which used Plug-up's vendor id
  hasLegacyLedger = facterLib.hasUsbDevice [
    "2581:1b7c"
    "2581:2b7c"
    "2581:3b7c"
    "2581:4b7c"
  ] report;
in
{
  options.hardware.facter.detected.ledger.enable =
    lib.mkEnableOption "Facter Ledger hardware wallet detection"
    // {
      default = isBaremetal && (hasLedger || hasLegacyLedger);
      defaultText = "hardware dependent";
    };

  config = lib.mkIf (config.hardware.facter.enable && config.hardware.facter.detected.ledger.enable) {
    hardware.ledger.enable = lib.mkDefault true;
  };
}
