# Prometheus exporters: services.prometheus.exporters.<name>
#
# Modelled on NixOS's exporter framework, cut down. Each exporter lives in
# ./exporters/<name>.nix and returns
#
#   {
#     port = <default port>;
#     extraOpts = { <exporter-specific options> };
#     serviceOpts = { <systemd.services definition, merged over the defaults> };
#   }
#
# Exporters run with DynamicUser unless serviceOpts sets
# serviceConfig.DynamicUser = "no"; those get a static <name>-exporter
# account, whose ids must be in ids.uids/ids.gids.
#
# To add one: write ./exporters/<name>.nix and add <name> to `exporters`.
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.prometheus.exporters;
  inherit (import ../lib.nix { inherit lib pkgs; }) yesNo;

  exporters = [ "node" ];

  exporterOpts = genAttrs exporters (
    name:
    import (./exporters + "/${name}.nix") {
      inherit
        config
        lib
        pkgs
        yesNo
        ;
    }
  );

  mkExporterOpts =
    { name, port }:
    {
      enable = mkEnableOption "the Prometheus ${name} exporter";

      port = mkOption {
        type = types.port;
        default = port;
        description = "Port to listen on.";
      };

      listenAddress = mkOption {
        type = types.str;
        default = "0.0.0.0";
        description = "Address to listen on.";
      };

      extraFlags = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Extra command-line flags to pass to the ${name} exporter.";
      };

      openFirewall = mkOption {
        type = types.bool;
        default = false;
        description = "Whether to open the exporter's port in the firewall.";
      };

      user = mkOption {
        type = types.str;
        default = "${name}-exporter";
        description = "User the ${name} exporter runs as (ignored with DynamicUser).";
      };

      group = mkOption {
        type = types.str;
        default = "${name}-exporter";
        description = "Group the ${name} exporter runs as (ignored with DynamicUser).";
      };
    };

  mkExporterOption =
    name: opts:
    mkOption {
      type = types.submodule {
        options =
          mkExporterOpts {
            inherit name;
            inherit (opts) port;
          }
          // (opts.extraOpts or { });
      };
      default = { };
      description = "Configuration for the Prometheus ${name} exporter.";
    };

  mkExporterConf =
    name: opts:
    let
      conf = cfg.${name};
      dynamicUser = (opts.serviceOpts.serviceConfig.DynamicUser or "yes") == "yes";
      staticUser = !dynamicUser && conf.user == "${name}-exporter";
      staticGroup = !dynamicUser && conf.group == "${name}-exporter";
    in
    mkIf conf.enable {
      users.users."${name}-exporter" = mkIf staticUser {
        isSystemUser = true;
        uid = config.ids.uids."${name}-exporter";
        inherit (conf) group;
        description = "Prometheus ${name} exporter service user";
      };
      users.groups."${name}-exporter" = mkIf staticGroup {
        gid = config.ids.gids."${name}-exporter";
      };

      networking.firewall.allowedTCPPorts = mkIf conf.openFirewall [ conf.port ];

      systemd.services."prometheus-${name}-exporter" = mkMerge [
        {
          description = "Prometheus ${name} exporter";
          wantedBy = [ "multi-user.target" ];
          after = [ "network.target" ];
          serviceConfig = mapAttrs (_: mkDefault) {
            Restart = "always";
            DynamicUser = "yes";
            User = conf.user;
            Group = conf.group;
            WorkingDirectory = "/tmp";
            PrivateTmp = yesNo true;
            # Hardening
            CapabilityBoundingSet = "";
            DevicePolicy = "closed";
            LockPersonality = yesNo true;
            MemoryDenyWriteExecute = yesNo true;
            NoNewPrivileges = yesNo true;
            PrivateDevices = yesNo true;
            ProtectClock = yesNo true;
            ProtectControlGroups = yesNo true;
            ProtectHome = yesNo true;
            ProtectHostname = yesNo true;
            ProtectKernelLogs = yesNo true;
            ProtectKernelModules = yesNo true;
            ProtectKernelTunables = yesNo true;
            ProtectSystem = "strict";
            RemoveIPC = yesNo true;
            RestrictAddressFamilies = "AF_INET AF_INET6";
            RestrictNamespaces = yesNo true;
            RestrictRealtime = yesNo true;
            RestrictSUIDSGID = yesNo true;
            SystemCallArchitectures = "native";
            UMask = "0077";
          };
        }
        opts.serviceOpts
      ];
    };
in

{
  options.services.prometheus.exporters = mapAttrs mkExporterOption exporterOpts;

  config = mkMerge (
    [
      {
        assertions = [
          {
            # Both generate prometheus-node-exporter.service
            assertion = !(cfg.node.enable && config.services.prometheus-node-exporter.enable);
            message = ''
              services.prometheus.exporters.node and corepkgs'
              services.prometheus-node-exporter both run the node exporter;
              enable only one of them.
            '';
          }
        ];
      }
    ]
    ++ mapAttrsToList mkExporterConf exporterOpts
  );
}
