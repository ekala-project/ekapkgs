# Auto-detect fingerprint readers supported by libfprint and enable fprintd
#
# devices.json lists the USB ids libfprint supports. To update it, run:
#   $(nix-build ekaos/modules/hardware/facter/fingerprint/update.nix)/bin/update-fprint-devices
{
  lib,
  config,
  ...
}:
let
  facterLib = import ../lib.nix lib;
  inherit (config.hardware.facter) report;
  isBaremetal = config.hardware.facter.detected.virtualisation.none.enable;

  devices = builtins.fromJSON (builtins.readFile ./devices.json);

  # A reader libfprint knows, wherever hwinfo filed it (usb, unknown,
  # fingerprint, ...)
  hasSupportedDevice = facterLib.hasUsbDevice (builtins.attrNames devices) report;

  # Fallback for readers newer than devices.json: a device hwinfo classifies
  # as a fingerprint reader, from a vendor libfprint has drivers for.
  # Goodix (0x27c6), Synaptics (0x06cb), Elan (0x04f3), AuthenTec (0x147e),
  # Validity (0x138a)
  knownVendors = [
    10182
    1739
    1267
    5246
    5002
  ];
  fingerprintDevices =
    (report.hardware.fingerprint or [ ]) ++ (report.hardware.fingerprint_reader or [ ]);
  hasKnownVendorReader = builtins.any (
    entry: builtins.elem (entry.vendor.value or 0) knownVendors
  ) fingerprintDevices;
in
{
  options.hardware.facter.detected.fingerprint.enable =
    lib.mkEnableOption "Facter fingerprint reader detection"
    // {
      default = isBaremetal && (hasSupportedDevice || hasKnownVendorReader);
      defaultText = "hardware dependent";
    };

  config =
    lib.mkIf (config.hardware.facter.enable && config.hardware.facter.detected.fingerprint.enable)
      {
        services.fprintd.enable = lib.mkDefault true;
      };
}
