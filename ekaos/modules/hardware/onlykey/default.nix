# OnlyKey hardware security key support
{ config, lib, ... }:
{
  options.hardware.onlykey = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Enable OnlyKey device (https://crp.to/p/) support.
      '';
    };
  };

  # OnlyKey's documentation (https://docs.crp.to/linux.html) requires these
  # udev rules for the key to work on Linux
  config = lib.mkIf config.hardware.onlykey.enable {
    services.udev.extraRules = builtins.readFile ./onlykey.udev;
  };
}
