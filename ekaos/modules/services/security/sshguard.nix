# sshguard — brute-force attack protection for SSH and other services
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.sshguard;

  useNft = config.networking.nftables.enable || config.networking.firewall.enable;

  configFile =
    let
      args = lib.concatStringsSep " " (
        [
          "-afb"
          "-p info"
          "-o cat"
          "-n1"
        ]
        ++ (map (name: "-t ${lib.escapeShellArg name}") cfg.services)
      );
      # The EkaOS firewall is nftables based, so the nft backend is used
      # whenever either the firewall or plain nftables is enabled.
      backend = if useNft then "sshg-fw-nft-sets" else "sshg-fw-ipset";
    in
    pkgs.writeText "sshguard.conf" ''
      BACKEND="${pkgs.sshguard}/libexec/${backend}"
      LOGREADER="LANG=C ${config.systemd.package}/bin/journalctl ${args}"
    '';

in
{

  ###### interface

  options = {

    services.sshguard = {
      enable = lib.mkOption {
        default = false;
        type = lib.types.bool;
        description = "Whether to enable the sshguard service.";
      };

      attack_threshold = lib.mkOption {
        default = 30;
        type = lib.types.int;
        description = ''
          Block attackers when their cumulative attack score exceeds threshold. Most attacks have a score of 10.
        '';
      };

      blacklist_threshold = lib.mkOption {
        default = null;
        example = 120;
        type = lib.types.nullOr lib.types.int;
        description = ''
          Blacklist an attacker when its score exceeds threshold. Blacklisted addresses are loaded from and added to blacklist-file.
        '';
      };

      blacklist_file = lib.mkOption {
        default = "/var/lib/sshguard/blacklist.db";
        type = lib.types.path;
        description = ''
          Blacklist an attacker when its score exceeds threshold. Blacklisted addresses are loaded from and added to blacklist-file.
        '';
      };

      blocktime = lib.mkOption {
        default = 120;
        type = lib.types.int;
        description = ''
          Block attackers for initially blocktime seconds after exceeding threshold. Subsequent blocks increase by a factor of 1.5.

          sshguard unblocks attacks at random intervals, so actual block times will be longer.
        '';
      };

      detection_time = lib.mkOption {
        default = 1800;
        type = lib.types.int;
        description = ''
          Remember potential attackers for up to detection_time seconds before resetting their score.
        '';
      };

      whitelist = lib.mkOption {
        default = [ ];
        example = [
          "198.51.100.56"
          "198.51.100.2"
        ];
        type = lib.types.listOf lib.types.str;
        description = ''
          Whitelist a list of addresses, hostnames, or address blocks.
        '';
      };

      services = lib.mkOption {
        default = [ "sshd" ];
        example = [
          "sshd"
          "exim"
        ];
        type = lib.types.listOf lib.types.str;
        description = ''
          Systemd services sshguard should receive logs of.
        '';
      };
    };
  };

  ###### implementation

  config = lib.mkIf cfg.enable {

    environment.etc."sshguard.conf".source = configFile;

    systemd.services.sshguard = {
      description = "SSHGuard brute-force attacks protection system";

      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];
      # NixOS ties this to firewall.service; the EkaOS firewall is loaded by
      # an activation script, so there is no unit to be part of.

      restartTriggers = [ configFile ];

      path =
        with pkgs;
        if useNft then
          [
            nftables
            iproute2
            systemd
          ]
        else
          [
            iptables
            ipset
            iproute2
            systemd
          ];

      # NixOS pre-creates ipsets and inserts iptables DROP rules in
      # preStart/postStop when networking.firewall is enabled. The EkaOS
      # firewall is nftables based and the nft-sets backend manages its own
      # table, so those hooks are not needed (and with the firewall disabled
      # NixOS adds no rules either).

      unitConfig.Documentation = "man:sshguard(8)";

      serviceConfig = {
        Type = "simple";
        ExecStart =
          let
            args = lib.concatStringsSep " " (
              [
                "-a ${toString cfg.attack_threshold}"
                "-p ${toString cfg.blocktime}"
                "-s ${toString cfg.detection_time}"
                (lib.optionalString (
                  cfg.blacklist_threshold != null
                ) "-b ${toString cfg.blacklist_threshold}:${cfg.blacklist_file}")
              ]
              ++ (map (name: "-w ${lib.escapeShellArg name}") cfg.whitelist)
            );
          in
          "${pkgs.sshguard}/bin/sshguard ${args}";
        Restart = "always";
        ProtectSystem = "strict";
        ProtectHome = "tmpfs";
        RuntimeDirectory = "sshguard";
        StateDirectory = "sshguard";
        CapabilityBoundingSet = "CAP_NET_ADMIN CAP_NET_RAW";
      };
    };
  };
}
