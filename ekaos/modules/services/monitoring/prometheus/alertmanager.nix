# Prometheus Alertmanager
#
# A minimal take on NixOS's services.prometheus.alertmanager. The
# configuration is freeform (RFC 42); secrets go in files the
# configuration points at (e.g. `smtp_auth_password_file`).
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.prometheus.alertmanager;
  mlib = import ../lib.nix { inherit lib pkgs; };
  inherit (mlib) yaml yesNo;

  alertmanagerYml =
    let
      yml =
        if cfg.configText != null then
          pkgs.writeText "alertmanager.yml" cfg.configText
        else
          yaml.generate "alertmanager.yml" cfg.configuration;
    in
    if cfg.checkConfig then
      pkgs.runCommand "alertmanager-checked.yml" { preferLocalBuild = true; } ''
        ln -s ${yml} $out
        ${cfg.package}/bin/amtool check-config $out
      ''
    else
      yml;

  cmdlineArgs = [
    "--config.file=${alertmanagerYml}"
    "--web.listen-address=${cfg.listenAddress}:${toString cfg.port}"
    "--storage.path=/var/lib/alertmanager"
  ]
  # A single instance needs no gossip port; without peers, turn it off
  ++ (
    if cfg.clusterPeers == [ ] then
      [ "--cluster.listen-address=" ]
    else
      map (p: "--cluster.peer=${p}") cfg.clusterPeers
  )
  ++ optional (cfg.webExternalUrl != null) "--web.external-url=${cfg.webExternalUrl}"
  ++ cfg.extraFlags;
in

{
  options.services.prometheus.alertmanager = {
    enable = mkEnableOption "the Prometheus Alertmanager";

    package = mkOption {
      type = types.package;
      default = pkgs.prometheus-alertmanager;
      defaultText = literalExpression "pkgs.prometheus-alertmanager";
      description = "The Alertmanager package to use.";
    };

    port = mkOption {
      type = types.port;
      default = 9093;
      description = "Port to listen on for the web interface and API.";
    };

    listenAddress = mkOption {
      type = types.str;
      default = "";
      example = "127.0.0.1";
      description = "Address to listen on; empty means all addresses.";
    };

    webExternalUrl = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "The URL under which Alertmanager is externally reachable.";
    };

    configuration = mkOption {
      type = types.nullOr yaml.type;
      default = null;
      example = literalExpression ''
        {
          route.receiver = "default";
          receivers = [ { name = "default"; } ];
        }
      '';
      description = "Alertmanager configuration (alertmanager.yml), freeform.";
    };

    configText = mkOption {
      type = types.nullOr types.lines;
      default = null;
      description = "Literal alertmanager.yml, used instead of `configuration` when set.";
    };

    checkConfig = mkOption {
      type = types.bool;
      default = true;
      description = "Check the configuration with amtool at build time.";
    };

    clusterPeers = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = ''
        Initial peers for HA clustering. With none, clustering is disabled
        (`--cluster.listen-address=`), unlike NixOS, which leaves it on.
      '';
    };

    extraFlags = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "Extra command-line flags to pass to Alertmanager.";
    };

    openFirewall = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to open the Alertmanager port in the firewall.";
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.configuration != null || cfg.configText != null;
        message = ''
          services.prometheus.alertmanager needs `configuration` or `configText`.
        '';
      }
    ];

    networking.firewall.allowedTCPPorts = mkIf cfg.openFirewall [ cfg.port ];

    systemd.services.alertmanager = {
      description = "Prometheus Alertmanager";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];
      serviceConfig = {
        ExecStart = "${cfg.package}/bin/alertmanager ${escapeShellArgs cmdlineArgs}";
        ExecReload = "${pkgs.coreutils}/bin/kill -HUP $MAINPID";
        Restart = "always";
        DynamicUser = yesNo true;
        StateDirectory = "alertmanager";
        WorkingDirectory = "/tmp";
        # Hardening
        CapabilityBoundingSet = "";
        LockPersonality = yesNo true;
        NoNewPrivileges = yesNo true;
        PrivateDevices = yesNo true;
        PrivateTmp = yesNo true;
        ProtectHome = yesNo true;
        ProtectKernelModules = yesNo true;
        ProtectKernelTunables = yesNo true;
        ProtectSystem = "strict";
        RestrictAddressFamilies = "AF_INET AF_INET6 AF_UNIX";
        RestrictNamespaces = yesNo true;
        RestrictRealtime = yesNo true;
        SystemCallArchitectures = "native";
      };
    };
  };
}
