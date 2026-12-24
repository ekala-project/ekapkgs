# Grafana Pyroscope: continuous profiling platform
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.pyroscope;
  # TODO(ekaos): use pkgs.formats.yaml once remarshal is packaged; JSON is
  # valid YAML, so the generated file is accepted by Pyroscope as-is.
  settingsFormat = pkgs.formats.json { };
in
{
  options.services.pyroscope = {
    enable = mkEnableOption "Pyroscope";

    package = mkPackageOption pkgs "pyroscope" { };

    openFirewall = mkOption {
      type = types.bool;
      default = false;
      description = "Whether or not to open the firewall for this service";
    };

    settings = mkOption {
      type = types.submodule {
        freeformType = settingsFormat.type;
        options = {
          server = {
            http_listen_address = mkOption {
              type = types.str;
              default = "127.0.0.1";
              description = "The server listen address";
            };
            http_listen_port = mkOption {
              type = types.port;
              default = 4040;
              description = "The port that Pyroscope should run on";
            };
          };
        };
      };
      default = { };
      description = ''
        Specify the configuration for Pyroscope in Nix.

        See <https://grafana.com/docs/pyroscope/latest/configure-server/reference-configuration-parameters/> for available options.
      '';
    };

    configFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = "Specify a path to a configuration file that Pyroscope should use.";
    };

    extraFlags = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "Additional arguments to pass to pyroscope";
    };
  };

  config = mkIf cfg.enable {
    # Pyroscope and its CLI
    environment.systemPackages = [ cfg.package ];

    assertions = [
      {
        assertion = ((cfg.settings == { }) != (cfg.configFile == null));
        message = ''
          Please specify a configuration for Pyroscope with either
          'services.pyroscope.settings' or
          'services.pyroscope.configFile'.
        '';
      }
    ];

    systemd.services.pyroscope = {
      description = "Grafana Pyroscope Service Daemon";
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig =
        let
          conf =
            if cfg.configFile == null then
              settingsFormat.generate "config.yaml" cfg.settings
            else
              cfg.configFile;
        in
        {
          ExecStart = escapeShellArgs (
            [
              "${getExe cfg.package}"
              "--config.file=${conf}"
            ]
            ++ cfg.extraFlags
          );
          DynamicUser = true;
          ProtectSystem = "full";
          DevicePolicy = "closed";
          WorkingDirectory = "/var/lib/pyroscope";
          StateDirectory = "pyroscope";
          Restart = "on-failure";
        };
    };

    networking.firewall.allowedTCPPorts = mkIf cfg.openFirewall [
      cfg.settings.server.http_listen_port
    ];
  };
}
