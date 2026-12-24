# Auto-detect Nitrokey devices
{
  lib,
  config,
  ...
}:
let
  facterLib = import ./lib.nix lib;
  inherit (config.hardware.facter) report;
  isBaremetal = config.hardware.facter.detected.virtualisation.none.enable;

  # Ids from nitrokey-udev-rules. Vendor 0x20a0 is a shared (Clay Logic)
  # vendor id, so only the Nitrokey products are matched.
  devices = [
    "20a0:4107" # CryptoStick 1.2
    "20a0:4108" # Pro
    "20a0:4109" # Storage
    "20a0:4211" # Start
    "20a0:4230" # HSM
    "20a0:4287" # FIDO U2F
    "20a0:42b1" # FIDO2
    "20a0:42b2" # 3A Mini/3A NFC/3C NFC
    "20a0:42b4" # Pro bootloader
    "20a0:42dd" # 3 NFC bootloader
    "20a0:42e8" # 3A Mini bootloader
    "20a0:42f3" # Passkey
    "20a0:42f4" # Passkey bootloader
    "03eb:2ff1" # Storage bootloader
    "2581:f1d0" # U2F (Plug-up id)
  ];
in
{
  options.hardware.facter.detected.nitrokey.enable =
    lib.mkEnableOption "Facter Nitrokey detection"
    // {
      default = isBaremetal && facterLib.hasUsbDevice devices report;
      defaultText = "hardware dependent";
    };

  config =
    lib.mkIf (config.hardware.facter.enable && config.hardware.facter.detected.nitrokey.enable)
      {
        hardware.nitrokey.enable = lib.mkDefault true;
      };
}
