# Machine Check Exception logger
# Ported from nixpkgs/nixos/modules/hardware/mcelog.nix
{
  config,
  lib,
  pkgs,
  ...
}:
{
  options = {

    hardware.mcelog = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Enable the Machine Check Exception logger.
        '';
      };
    };

  };

  config = lib.mkIf config.hardware.mcelog.enable {
    systemd.packages = [ pkgs.mcelog ];

    # The unit comes from the package; a systemd.services entry would replace
    # it with a generated one, so enable it and harden it with a drop-in.
    systemd.install.system."mcelog.service".wantedBy = [ "multi-user.target" ];

    environment.etc."systemd/system/mcelog.service.d/ekaos.conf".text = ''
      [Service]
      ProtectHome=true
      PrivateNetwork=true
      PrivateTmp=true
    '';
  };
}
