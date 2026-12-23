# Auto-detect InfiniBand adapters
{
  lib,
  config,
  ...
}:
let
  inherit (config.hardware.facter) report;
  isBaremetal = config.hardware.facter.detected.virtualisation.none.enable;

  # InfiniBand-only drivers. mlx4_core/mlx5_core are left out: they also
  # drive plain Ethernet ConnectX cards.
  ibDrivers = [
    "mlx4_ib"
    "mlx5_ib"
    "ib_qib"
    "ib_mthca"
    "hfi1"
    "ib_ipoib"
  ];
  hasIbDriver = builtins.any (
    entry: lib.any (m: builtins.elem m ibDrivers) (entry.driver_modules or [ ])
  ) ((report.hardware.network_controller or [ ]) ++ (report.hardware.network_interface or [ ]));

  # PCI class 02.07 (InfiniBand controller) or an IPoIB interface
  isIbClass = entry: lib.hasInfix "infiniband" (lib.toLower (entry.sub_class.name or ""));
  hasIbClass = builtins.any isIbClass (
    (report.hardware.network_controller or [ ]) ++ (report.hardware.network_interface or [ ])
  );
in
{
  options.hardware.facter.detected.infiniband.enable =
    lib.mkEnableOption "Facter InfiniBand detection"
    // {
      default = isBaremetal && (hasIbDriver || hasIbClass);
      defaultText = "hardware dependent";
    };

  config =
    lib.mkIf (config.hardware.facter.enable && config.hardware.facter.detected.infiniband.enable)
      {
        hardware.infiniband.enable = lib.mkDefault true;
      };
}
