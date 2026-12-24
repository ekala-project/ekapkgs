# Auto-configure network interfaces for DHCP and wireless firmware based on detected hardware
{ config, lib, ... }:
let
  inherit (config.hardware.facter) report;
  intelCfg = config.hardware.facter.detected.networking.intel;

  # Intel Corp. (0x8086) wireless controllers with the given PCI device ids
  hasIntelWireless =
    deviceIds:
    lib.any (
      {
        vendor ? { },
        device ? { },
        ...
      }:
      (vendor.value or 0) == 32902 && lib.elem (device.value or 0) deviceIds
    ) (report.hardware.network_controller or [ ]);

  # Filter to physical network interfaces suitable for DHCP
  physicalInterfaces = lib.filter (
    iface:
    let
      validTypes = [
        "Ethernet"
        "WLAN"
        "USB-Link"
        "Network Interface"
      ];
    in
    lib.elem (iface.sub_class.name or "") validTypes
  ) (config.hardware.facter.report.hardware.network_interface or [ ]);

  detectedInterfaceNames = lib.concatMap (iface: iface.unix_device_names or [ ]) physicalInterfaces;
  interfaceNames = config.hardware.facter.detected.dhcp.interfaces;

  perInterfaceConfig = lib.listToAttrs (
    lib.map (name: {
      inherit name;
      value = {
        useDHCP = lib.mkDefault true;
      };
    }) interfaceNames
  );
in
{
  options.hardware.facter.detected.networking.intel = {
    _2200BG.enable = lib.mkEnableOption "the Facter Intel 2200BG module" // {
      default = hasIntelWireless [
        4163 # 0x1043
        4175 # 0x104f
        16928 # 0x4220
        16929 # 0x4221
        16931 # 0x4223
        16932 # 0x4224
      ];
      defaultText = "hardware dependent";
    };

    _3945ABG.enable = lib.mkEnableOption "the Facter Intel 3945ABG module" // {
      default = hasIntelWireless [
        16930 # 0x4222 3945ABG
        16935 # 0x4227 3945ABG
        16937 # 0x4229 4965AGN
        16944 # 0x4230 4965AGN
      ];
      defaultText = "hardware dependent";
    };
  };

  options.hardware.facter.detected.dhcp = {
    enable = lib.mkEnableOption "Facter DHCP auto-configuration" // {
      default = builtins.length (config.hardware.facter.report.hardware.network_interface or [ ]) > 0;
      defaultText = "hardware dependent";
    };

    interfaces = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = detectedInterfaceNames;
      defaultText = "auto-detected from facter report";
      description = "Network interfaces to configure with DHCP.";
      example = [
        "eth0"
        "wlan0"
      ];
    };
  };

  config = lib.mkIf config.hardware.facter.enable (
    lib.mkMerge [
      (lib.mkIf config.hardware.facter.detected.dhcp.enable {
        networking.useDHCP = lib.mkDefault true;
        networking.interfaces = perInterfaceConfig;
      })
      {
        networking.enableIntel2200BGFirmware = lib.mkIf intelCfg._2200BG.enable (lib.mkDefault true);
        # iwlwifi-3945/4965 firmware ships in linux-firmware
        hardware.enableRedistributableFirmware = lib.mkIf intelCfg._3945ABG.enable (lib.mkDefault true);
      }
    ]
  );
}
