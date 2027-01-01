# Docker container runtime
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.virtualisation.docker;

  settingsFormat = pkgs.formats.json { };
  daemonJson = settingsFormat.generate "daemon.json" cfg.daemon.settings;
in

{
  # Checked whether or not virtualisation.docker.enable is set, since
  # rootless Docker does not need the system daemon.
  imports = [
    {
      assertions = [
        {
          assertion = !cfg.rootless.enable;
          message = "virtualisation.docker.rootless.enable is not supported on ekaOS yet: it needs subordinate uid/gid ranges (/etc/subuid, /etc/subgid) and newuidmap/newgidmap setuid wrappers, which ekaOS does not provide.";
        }
      ];
    }
  ];

  options = {
    virtualisation.docker = {
      enable = mkOption {
        type = types.bool;
        default = false;
        description = "Whether to enable the Docker container runtime.";
      };

      package = mkOption {
        type = types.package;
        default = pkgs.docker or (throw "docker package not available");
        defaultText = literalExpression "pkgs.docker";
        description = "The Docker package to use.";
      };

      enableOnBoot = mkOption {
        type = types.bool;
        default = true;
        description = "Whether to start Docker at boot.";
      };

      storageDriver = mkOption {
        type = types.nullOr (
          types.enum [
            "aufs"
            "btrfs"
            "devicemapper"
            "overlay"
            "overlay2"
            "zfs"
          ]
        );
        default = null;
        description = ''
          Storage driver for Docker. null uses Docker's default (overlay2).
        '';
      };

      logDriver = mkOption {
        type = types.enum [
          "none"
          "json-file"
          "syslog"
          "journald"
          "gelf"
          "fluentd"
          "awslogs"
          "splunk"
          "etwlogs"
          "gcplogs"
        ];
        default = "journald";
        description = "Default logging driver for Docker containers.";
      };

      liveRestore = mkOption {
        type = types.bool;
        default = true;
        description = "Whether containers should remain running when the daemon stops.";
      };

      daemon.settings = mkOption {
        type = types.submodule { freeformType = settingsFormat.type; };
        default = { };
        example = {
          ipv6 = true;
          fixed-cidr-v6 = "fd00::/80";
          log-opts.max-size = "10m";
        };
        description = ''
          Configuration for dockerd, written to {file}`/etc/docker/daemon.json`
          and passed with `--config-file`. See
          <https://docs.docker.com/reference/cli/dockerd/#daemon-configuration-file>.

          {option}`storageDriver`, {option}`logDriver` and
          {option}`liveRestore` are set here with `mkDefault` (dockerd
          rejects a directive given both as a flag and in the file), so
          they can also be overridden through this option.
        '';
      };

      extraOptions = mkOption {
        type = types.lines;
        default = "";
        description = "Extra command-line options for the Docker daemon.";
      };

      extraPackages = mkOption {
        type = types.listOf types.package;
        default = [ ];
        description = "Extra packages available to the Docker daemon.";
      };

      autoPrune = {
        enable = mkOption {
          type = types.bool;
          default = false;
          description = "Whether to periodically prune unused Docker data.";
        };

        dates = mkOption {
          type = types.str;
          default = "weekly";
          description = "Schedule for Docker pruning (calendar spec).";
        };

        flags = mkOption {
          type = types.listOf types.str;
          default = [ ];
          example = [
            "--all"
            "--volumes"
          ];
          description = "Flags passed to docker system prune.";
        };
      };

      rootless = {
        enable = mkOption {
          type = types.bool;
          default = false;
          description = ''
            Whether to enable rootless Docker.

            Not supported yet: ekaOS has no subordinate uid/gid ranges
            (/etc/subuid, /etc/subgid) and no newuidmap/newgidmap setuid
            wrappers, both of which rootlesskit needs. Enabling this fails
            evaluation instead of being silently ignored.
          '';
        };
      };
    };

    services.docker = {
      enable = mkOption {
        type = types.bool;
        default = false;
        description = "Whether to enable the Docker service.";
      };
      description = mkOption {
        type = types.str;
        default = "Docker Container Runtime";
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
        description = "User to run service as.";
      };
      restartPolicy = mkOption {
        type = types.str;
        default = "always";
        description = "Restart policy.";
      };
      systemd = mkOption {
        type = types.attrsOf types.anything;
        default = { };
        description = "Systemd-specific options.";
      };
    };
  };

  config = mkIf cfg.enable {
    users.groups.docker.gid = mkDefault config.ids.gids.docker;

    environment.systemPackages = [ cfg.package ] ++ cfg.extraPackages;

    virtualisation.docker.daemon.settings = {
      group = mkDefault "docker";
      log-driver = mkDefault cfg.logDriver;
      live-restore = mkDefault cfg.liveRestore;
      storage-driver = mkIf (cfg.storageDriver != null) (mkDefault cfg.storageDriver);
    };

    environment.etc."docker/daemon.json".source = daemonJson;

    services.docker = {
      enable = true;
      command = "${cfg.package}/bin/dockerd";
      # The store path (not /etc/docker/daemon.json) so that changing the
      # settings changes the unit.
      args = [ "--config-file=${daemonJson}" ];
      user = "root";
      restartPolicy = "always";
      systemd = {
        after = [
          "network.target"
          "firewall.service"
        ];
        wantedBy = mkIf cfg.enableOnBoot [ "multi-user.target" ];
      };
    };

    # Auto-prune timer
    timers.docker-prune = mkIf cfg.autoPrune.enable {
      enable = true;
      description = "Docker system prune";
      schedule.calendar = cfg.autoPrune.dates;
      schedule.persistent = true;
      script = "${cfg.package}/bin/docker system prune -f ${concatStringsSep " " cfg.autoPrune.flags}";
      user = "root";
    };
  };
}
