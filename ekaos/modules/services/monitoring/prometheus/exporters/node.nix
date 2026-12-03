# Prometheus node exporter: machine metrics (CPU, memory, disks, network)
{
  config,
  lib,
  pkgs,
  yesNo,
}:

let
  cfg = config.services.prometheus.exporters.node;
  inherit (lib)
    mkOption
    types
    elem
    escapeShellArgs
    optionals
    concatStringsSep
    literalExpression
    ;
  collectorIsEnabled = c: elem c cfg.enabledCollectors;
  collectorIsDisabled = c: elem c cfg.disabledCollectors;
in
{
  port = 9100;

  extraOpts = {
    package = mkOption {
      type = types.package;
      default = pkgs.prometheus-node-exporter;
      defaultText = literalExpression "pkgs.prometheus-node-exporter";
      description = "The node exporter package to use.";
    };

    enabledCollectors = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [ "systemd" ];
      description = "Collectors to enable in addition to the default ones.";
    };

    disabledCollectors = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [ "timex" ];
      description = "Default collectors to disable.";
    };
  };

  serviceOpts = {
    serviceConfig = {
      # A static user, as on NixOS, so collectors that talk to logind or
      # systemd over D-Bus can be granted access by name
      DynamicUser = "no";
      RuntimeDirectory = "prometheus-node-exporter";
      ExecStart = "${cfg.package}/bin/node_exporter ${
        escapeShellArgs (
          map (c: "--collector.${c}") cfg.enabledCollectors
          ++ map (c: "--no-collector.${c}") cfg.disabledCollectors
          ++ [ "--web.listen-address=${cfg.listenAddress}:${toString cfg.port}" ]
          ++ cfg.extraFlags
        )
      }";
      RestrictAddressFamilies = concatStringsSep " " (
        [
          "AF_INET"
          "AF_INET6"
        ]
        # D-Bus over unix sockets for the logind and systemd collectors
        ++ optionals (collectorIsEnabled "logind" || collectorIsEnabled "systemd") [ "AF_UNIX" ]
        # netlink for the netdev (default), network_route and wifi collectors
        ++ optionals (
          collectorIsEnabled "network_route" || collectorIsEnabled "wifi" || !collectorIsDisabled "netdev"
        ) [ "AF_NETLINK" ]
      );
      # The timex collector reads the clock state
      ProtectClock = yesNo (collectorIsDisabled "timex");
    };
  };
}
