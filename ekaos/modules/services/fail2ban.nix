# fail2ban — ban hosts that cause authentication failures
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.fail2ban;
  sshd = config.services.openssh;

  sshdPorts = toList (sshd.settings.ports or 22);

  # Site configuration. ekaOS logs to the journal and filters with nftables,
  # so every jail reads the journal and bans through nftables by default.
  jailLocal = ''
    [DEFAULT]
    backend = systemd
    banaction = ${cfg.banaction}
    banaction_allports = ${cfg.banactionAllPorts}
    bantime = ${cfg.bantime}
    maxretry = ${toString cfg.maxretry}
    ignoreip = ${concatStringsSep " " cfg.ignoreIP}

  ''
  + concatStringsSep "\n" (
    mapAttrsToList (name: body: ''
      [${name}]
      ${body}
    '') cfg.jails
  );

  # Stock configuration shipped by the package (filters, actions, defaults).
  stockConfig = [
    "action.d"
    "filter.d"
    "fail2ban.conf"
    "jail.conf"
    "paths-common.conf"
    "paths-debian.conf"
  ];
in

{
  options.services.fail2ban = {
    enable = mkEnableOption "fail2ban, a log-scanning ban daemon";

    package = mkOption {
      type = types.package;
      default = pkgs.fail2ban;
      description = "fail2ban package to use.";
    };

    banaction = mkOption {
      type = types.str;
      default = "nftables-multiport";
      description = "Default action (from action.d) used to ban a host on a jail's ports.";
    };

    banactionAllPorts = mkOption {
      type = types.str;
      default = "nftables-allports";
      description = "Default action used by jails that ban a host on all ports.";
    };

    bantime = mkOption {
      type = types.str;
      default = "10m";
      example = "1h";
      description = "How long a host stays banned (fail2ban time abbreviation).";
    };

    maxretry = mkOption {
      type = types.ints.positive;
      default = 5;
      description = "Failures within findtime after which a host is banned.";
    };

    ignoreIP = mkOption {
      type = types.listOf types.str;
      default = [
        "127.0.0.1/8"
        "::1"
      ];
      example = [
        "127.0.0.1/8"
        "::1"
        "192.168.1.0/24"
      ];
      description = "Addresses and networks that are never banned.";
    };

    jails = mkOption {
      type = types.attrsOf types.lines;
      default = { };
      example = literalExpression ''
        {
          nginx-http-auth = '''
            enabled = true
          ''';
        }
      '';
      description = ''
        Jail sections for jail.local, keyed by jail name. Each value is the
        body of the section. Jails defined in the stock jail.conf only need
        `enabled = true`. When {option}`services.openssh.enable` is set, an
        `sshd` jail matching its ports and unit is enabled by default.
      '';
    };

    # Service interface (set automatically)
    description = mkOption {
      type = types.str;
      default = "fail2ban";
      description = "Service description.";
    };
    command = mkOption {
      type = types.str;
      internal = true;
      description = "Command to run (set automatically).";
    };
    args = mkOption {
      type = types.listOf types.str;
      internal = true;
      default = [ ];
      description = "Command arguments (set automatically).";
    };
    user = mkOption {
      type = types.str;
      default = "root";
      description = "User to run fail2ban as (it needs to manage nftables).";
    };
    restartPolicy = mkOption {
      type = types.str;
      default = "on-failure";
      description = "Restart policy.";
    };
    environment = mkOption {
      type = types.attrsOf types.str;
      default = { };
      description = "Environment variables for the service.";
    };
    path = mkOption {
      type = types.listOf types.package;
      default = [ ];
      description = "Packages added to the service's PATH.";
    };
    systemd = mkOption {
      type = types.attrsOf types.anything;
      default = { };
      description = "Systemd-specific options.";
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    services.fail2ban = {
      jails.sshd = mkIf sshd.enable (mkDefault ''
        enabled = true
        port = ${concatMapStringsSep "," toString sshdPorts}
        journalmatch = _SYSTEMD_UNIT=openssh.service + _COMM=sshd + _COMM=sshd-session
      '');

      # Same invocation as the package's unit (foreground, no socket check).
      command = "${cfg.package}/bin/fail2ban-server";
      args = [
        "-xf"
        "start"
      ];
      environment.PYTHONNOUSERSITE = "1";
      # Ban actions run nft; ip is used by some actions.
      path = [
        pkgs.nftables
        pkgs.iproute2
      ];
      systemd = {
        after = [
          "network.target"
          "nftables.service"
        ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          ExecStop = "${cfg.package}/bin/fail2ban-client stop";
          ExecReload = "${cfg.package}/bin/fail2ban-client reload";
          RuntimeDirectory = "fail2ban";
          RuntimeDirectoryPreserve = "yes";
          StateDirectory = "fail2ban";
          RestartPreventExitStatus = "0 255";
        };
      };
    };

    environment.etc = mkMerge [
      (listToAttrs (
        map (
          name: nameValuePair "fail2ban/${name}" { source = "${cfg.package}/etc/fail2ban/${name}"; }
        ) stockConfig
      ))
      {
        # Log to the journal rather than /var/log/fail2ban.log.
        "fail2ban/fail2ban.d/ekaos.local".text = ''
          [Definition]
          logtarget = SYSTEMD-JOURNAL
        '';
        "fail2ban/jail.local".text = jailLocal;
      }
    ];
  };
}
