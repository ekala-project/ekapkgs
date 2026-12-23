# Grafana dashboards
#
# A minimal take on NixOS's services.grafana.
#
# `settings` is rendered to grafana.ini as is. Grafana expands
# `$__file{/path}` and `$__env{VAR}` in values itself, which is how
# secrets stay out of the store:
#
#   services.grafana.settings.security.admin_password = "$__file{/run/secrets/grafana-admin}";
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.grafana;
  mlib = import ./lib.nix { inherit lib pkgs; };
  inherit (mlib) yaml yesNo;

  # Nulls are left out, so a key can be unset by setting it to null
  configFile = pkgs.writeText "grafana.ini" (
    generators.toINI { } (mapAttrs (_: filterAttrs (_: v: v != null)) cfg.settings)
  );

  provisionFileOrDir =
    what: filename:
    if cfg.provision.${what}.path != null then
      cfg.provision.${what}.path
    else if cfg.provision.${what}.settings != null then
      yaml.generate "${filename}.yaml" cfg.provision.${what}.settings
    else
      null;

  linkProvision =
    dir: src:
    optionalString (src != null) ''
      if [ -d ${src} ]; then
        for f in ${src}/*; do ln -s "$f" $out/${dir}/; done
      else
        ln -s ${src} $out/${dir}/${dir}.yaml
      fi
    '';

  provisionConfDir = pkgs.runCommand "grafana-provisioning" { preferLocalBuild = true; } ''
    mkdir -p $out/{alerting,datasources,dashboards,plugins}
    ${linkProvision "datasources" (provisionFileOrDir "datasources" "datasources")}
    ${linkProvision "dashboards" (provisionFileOrDir "dashboards" "dashboards")}
  '';

  provisionType =
    { listName, example }:
    types.nullOr (
      types.submodule {
        freeformType = yaml.type;
        options = {
          apiVersion = mkOption {
            type = types.int;
            default = 1;
            description = "Config file version.";
          };
          ${listName} = mkOption {
            type = types.listOf yaml.type;
            default = [ ];
            inherit example;
            description = "Grafana ${listName} to provision (freeform).";
          };
        };
      }
    );

  provisionOpts =
    {
      what,
      listName,
      example,
    }:
    {
      settings = mkOption {
        type = provisionType { inherit listName example; };
        default = null;
        description = ''
          Grafana ${what} provisioning file, as Nix values. See
          https://grafana.com/docs/grafana/latest/administration/provisioning/
        '';
      };

      path = mkOption {
        type = types.nullOr types.path;
        default = null;
        description = ''
          A ${what} provisioning file, or a directory of them, used instead
          of `settings`.
        '';
      };
    };
in

{
  options.services.grafana = {
    enable = mkEnableOption "Grafana, a metrics dashboard and graph editor";

    settings = mkOption {
      type = types.attrsOf (types.attrsOf types.anything);
      default = { };
      example = {
        server = {
          http_addr = "127.0.0.1";
          http_port = 3000;
        };
      };
      description = ''
        Grafana settings (INI sections as nested attrs), rendered to
        grafana.ini.
      '';
    };

    package = mkOption {
      type = types.package;
      default = pkgs.grafana;
      defaultText = literalExpression "pkgs.grafana";
      description = "The Grafana package to use.";
    };

    dataDir = mkOption {
      type = types.str;
      default = "/var/lib/grafana";
      description = "Data directory (database, plugins, logs), owned by the grafana user.";
    };

    openFirewall = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to open `settings.server.http_port` in the firewall.";
    };

    provision = {
      enable = mkEnableOption "provisioning of Grafana datasources and dashboards";

      datasources = provisionOpts {
        what = "datasources";
        listName = "datasources";
        example = literalExpression ''
          [
            {
              name = "Prometheus";
              type = "prometheus";
              url = "http://localhost:9090";
              isDefault = true;
            }
          ]
        '';
      };

      dashboards = provisionOpts {
        what = "dashboards";
        listName = "providers";
        example = literalExpression ''
          [
            {
              name = "default";
              options.path = ./dashboards;
            }
          ]
        '';
      };
    };
  };

  config = mkIf cfg.enable {
    assertions =
      map
        (what: {
          assertion = cfg.provision.${what}.settings == null || cfg.provision.${what}.path == null;
          message = "services.grafana.provision.${what}: set either settings or path, not both.";
        })
        [
          "datasources"
          "dashboards"
        ];

    services.grafana.settings = {
      server = {
        http_addr = mkDefault "127.0.0.1";
        http_port = mkDefault 3000;
      };
      paths = {
        data = mkDefault cfg.dataDir;
        logs = mkDefault "${cfg.dataDir}/log";
        plugins = mkDefault "${cfg.dataDir}/plugins";
        provisioning = mkIf cfg.provision.enable (mkDefault "${provisionConfDir}");
      };
      analytics.reporting_enabled = mkDefault false;
    };

    users.users.grafana = {
      isSystemUser = true;
      uid = config.ids.uids.grafana;
      group = "grafana";
      description = "Grafana user";
      homeDirectory = cfg.dataDir;
      createHome = true;
    };
    users.groups.grafana.gid = config.ids.gids.grafana;

    networking.firewall.allowedTCPPorts = mkIf cfg.openFirewall [ cfg.settings.server.http_port ];

    systemd.services.grafana = {
      description = "Grafana dashboards";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];
      serviceConfig = {
        # The package's share/grafana holds conf/defaults.ini and public/;
        # everything Grafana writes goes to the paths.* set above
        ExecStart = "${cfg.package}/bin/grafana server -homepath ${cfg.package}/share/grafana -config ${configFile}";
        User = "grafana";
        Group = "grafana";
        Restart = "on-failure";
        WorkingDirectory = cfg.dataDir;
        RuntimeDirectory = "grafana";
        RuntimeDirectoryMode = "0755";
        # Hardening
        CapabilityBoundingSet = "";
        DeviceAllow = "";
        LockPersonality = yesNo true;
        NoNewPrivileges = yesNo true;
        PrivateDevices = yesNo true;
        PrivateTmp = yesNo true;
        ProtectClock = yesNo true;
        ProtectControlGroups = yesNo true;
        ProtectHome = yesNo true;
        ProtectHostname = yesNo true;
        ProtectKernelLogs = yesNo true;
        ProtectKernelModules = yesNo true;
        ProtectKernelTunables = yesNo true;
        ProtectProc = "invisible";
        ProtectSystem = "full";
        RemoveIPC = yesNo true;
        RestrictAddressFamilies = "AF_INET AF_INET6 AF_UNIX";
        RestrictNamespaces = yesNo true;
        RestrictRealtime = yesNo true;
        RestrictSUIDSGID = yesNo true;
        SystemCallArchitectures = "native";
        UMask = "0027";
      };
    };
  };
}
