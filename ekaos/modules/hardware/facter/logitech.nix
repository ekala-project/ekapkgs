# Auto-detect Logitech wireless receivers and G15-style LCD keyboards
{
  lib,
  config,
  ...
}:
let
  facterLib = import ./lib.nix lib;
  inherit (config.hardware.facter) report;
  isBaremetal = config.hardware.facter.detected.virtualisation.none.enable;

  # Receivers known to Solaar (lib/logitech_receiver/base_usb.py): Bolt,
  # Unifying, Nano, Lightspeed and EX100, plus Lenovo's rebranded Nano
  receivers =
    map (p: "046d:${p}") [
      "c548" # Bolt
      "c52b" # Unifying
      "c532" # Unifying
      "c52f"
      "c518"
      "c51a"
      "c51b"
      "c521"
      "c525"
      "c526"
      "c52e"
      "c531"
      "c534"
      "c535"
      "c537"
      "c539" # Lightspeed
      "c53a"
      "c53d"
      "c53f"
      "c541"
      "c545"
      "c547"
      "c54d"
      "c517" # EX100 27 MHz
    ]
    ++ [ "17ef:6042" ];

  lcdDevices = map (p: "046d:${p}") config.hardware.logitech.lcd.devices;
in
{
  options.hardware.facter.detected.logitech = {
    wireless.enable = lib.mkEnableOption "Facter Logitech wireless receiver detection" // {
      default = isBaremetal && facterLib.hasUsbDevice receivers report;
      defaultText = "hardware dependent";
    };

    lcd.enable = lib.mkEnableOption "Facter Logitech LCD keyboard detection" // {
      default = isBaremetal && facterLib.hasUsbDevice lcdDevices report;
      defaultText = "hardware dependent";
    };
  };

  config = lib.mkIf config.hardware.facter.enable {
    hardware.logitech.wireless.enable = lib.mkIf config.hardware.facter.detected.logitech.wireless.enable (
      lib.mkDefault true
    );
    hardware.logitech.lcd.enable = lib.mkIf config.hardware.facter.detected.logitech.lcd.enable (
      lib.mkDefault true
    );
  };
}
