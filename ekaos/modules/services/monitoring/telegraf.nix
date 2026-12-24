# Telegraf: plugin-driven metrics collection agent
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.telegraf;

  settingsFormat = pkgs.formats.toml { };
  configFile = settingsFormat.generate "config.toml" cfg.extraConfig;
in
{
  options.services.telegraf = {
    enable = mkEnableOption "telegraf server";

    package = mkPackageOption pkgs "telegraf" { };

    environmentFiles = mkOption {
      type = types.listOf types.path;
      default = [ ];
      example = [ "/run/keys/telegraf.env" ];
      description = ''
        File to load as environment file. Environment variables from this file
        will be interpolated into the config file using envsubst with this
        syntax: `$ENVIRONMENT` or `''${VARIABLE}`.
        This is useful to avoid putting secrets into the nix store.
      '';
    };

    extraConfig = mkOption {
      default = { };
      description = "Extra configuration options for telegraf";
      type = settingsFormat.type;
      example = {
        outputs.influxdb = {
          urls = [ "http://localhost:8086" ];
          database = "telegraf";
        };
        inputs.statsd = {
          service_address = ":8125";
          delete_timings = true;
        };
      };
    };
  };

  config = mkIf cfg.enable {
    services.telegraf.extraConfig = {
      inputs = { };
      outputs = { };
    };

    systemd.services.telegraf =
      let
        finalConfigFile = if cfg.environmentFiles == [ ] then configFile else "/run/telegraf/config.toml";
      in
      {
        description = "Telegraf Agent";
        wantedBy = [ "multi-user.target" ];
        wants = [ "network-online.target" ];
        after = [ "network-online.target" ];
        path =
          optional (cfg.extraConfig.inputs ? procstat) pkgs.procps
          ++ optional (cfg.extraConfig.inputs ? ping) pkgs.iputils;
        serviceConfig = {
          EnvironmentFile = cfg.environmentFiles;
          # NixOS uses the Go envsubst; gettext's envsubst substitutes the
          # same `$VAR` / `''${VAR}` syntax from stdin.
          ExecStartPre = optional (cfg.environmentFiles != [ ]) (
            pkgs.writeShellScript "pre-start" ''
              umask 077
              ${pkgs.gettext}/bin/envsubst < "${configFile}" > /run/telegraf/config.toml
            ''
          );
          ExecStart = "${cfg.package}/bin/telegraf -config ${finalConfigFile}";
          ExecReload = "${pkgs.coreutils}/bin/kill -HUP $MAINPID";
          RuntimeDirectory = "telegraf";
          User = "telegraf";
          Group = "telegraf";
          Restart = "on-failure";
          Type = "notify";
          # for ping probes
          AmbientCapabilities = [ "CAP_NET_RAW" ];
        };
      };

    users.users.telegraf = {
      uid = mkDefault config.ids.uids.telegraf;
      group = "telegraf";
      description = "telegraf daemon user";
      isSystemUser = true;
    };

    users.groups.telegraf.gid = mkDefault config.ids.gids.telegraf;
  };
}
