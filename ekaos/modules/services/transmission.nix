# Transmission BitTorrent daemon
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.transmission;

  # Effective settings.json contents (before credentialsFile is merged in)
  finalSettings = {
    # Directories
    download-dir = "${cfg.home}/Downloads";
    incomplete-dir = "${cfg.home}/.incomplete";
    incomplete-dir-enabled = true;

    # RPC / web interface
    rpc-enabled = true;
    rpc-bind-address = "0.0.0.0";
    rpc-port = cfg.settings.rpcPort;
    rpc-whitelist-enabled = cfg.settings.rpcWhitelistEnabled;
    rpc-whitelist = cfg.settings.rpcWhitelist;
    rpc-host-whitelist-enabled = false;

    # Peer settings
    peer-port = cfg.settings.peerPort;
    peer-port-random-on-start = false;

    # Protocol
    dht-enabled = true;
    pex-enabled = true;
    utp-enabled = true;
    encryption = 1;
  }
  // cfg.settings.extraSettings;

  settingsFile = pkgs.writeText "settings.json" (builtins.toJSON finalSettings);

  # Directories transmission expects to exist, derived from the effective
  # settings so extraSettings overrides are honoured.
  downloadDirs = [
    finalSettings.download-dir
  ]
  ++ optional (finalSettings.incomplete-dir-enabled or false) finalSettings.incomplete-dir
  ++ optional (
    (finalSettings.watch-dir-enabled or false) && finalSettings ? watch-dir
  ) finalSettings.watch-dir;

  # Runs as root (ExecStartPre=+) so it can read a root-only credentialsFile.
  # transmission rewrites settings.json when it exits, so it is regenerated
  # on every start rather than once at activation.
  writeSettings = pkgs.writeShellScript "transmission-settings" ''
    set -eu
    ${pkgs.jq}/bin/jq --slurp add ${settingsFile} ${escapeShellArg cfg.credentialsFile} |
      ${pkgs.coreutils}/bin/install -D -m 600 \
        -o ${escapeShellArg cfg.user} -g ${escapeShellArg cfg.group} \
        /dev/stdin ${escapeShellArg "${cfg.home}/settings.json"}
  '';

in

{
  options.services.transmission = {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to enable the Transmission BitTorrent daemon.";
    };

    description = mkOption {
      type = types.str;
      default = "Transmission BitTorrent Daemon";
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
      default = "transmission";
      description = "User to run Transmission as.";
    };

    group = mkOption {
      type = types.str;
      default = "transmission";
      description = "Group to run Transmission as.";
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

    ports = mkOption {
      type = types.attrsOf types.anything;
      default = { };
      description = "Port contracts for this service.";
    };

    environment = mkOption {
      type = types.attrsOf types.str;
      default = { };
      description = "Environment variables for the service.";
    };

    preStart = mkOption {
      type = types.lines;
      default = "";
      description = "Shell commands to run before starting the daemon.";
    };

    package = mkOption {
      type = types.package;
      default = pkgs.transmission;
      description = "Transmission package to use.";
    };

    home = mkOption {
      type = types.str;
      default = "/var/lib/transmission";
      description = "Home/data directory for Transmission.";
    };

    openFirewall = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to open the peer port in the firewall.";
    };

    openRPCPort = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to open the RPC/web interface port in the firewall.";
    };

    credentialsFile = mkOption {
      type = types.str;
      default = "/dev/null";
      example = "/var/lib/secrets/transmission/settings.json";
      description = ''
        Path to a JSON file merged into settings.json when the daemon starts,
        for secrets such as `rpc-username` and `rpc-password` that should not
        end up in the Nix store. Read as root, so it may be root-only.
      '';
    };

    downloadDirPermissions = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "0775";
      description = ''
        Mode applied to the download, incomplete and watch directories.
        `null` leaves the default (0755 when created). You may also want to
        set `umask` in `settings.extraSettings`.
      '';
    };

    settings = mkOption {
      type = types.submodule {
        options = {
          peerPort = mkOption {
            type = types.port;
            default = 51413;
            description = "Port for BitTorrent peer connections.";
          };

          rpcPort = mkOption {
            type = types.port;
            default = 9091;
            description = "Port for the RPC/web interface.";
          };

          rpcWhitelistEnabled = mkOption {
            type = types.bool;
            default = true;
            description = "Whether to enable RPC whitelist.";
          };

          rpcWhitelist = mkOption {
            type = types.str;
            default = "127.0.0.1,::1";
            description = "Comma-separated list of IP addresses allowed to access RPC.";
          };

          extraSettings = mkOption {
            type = types.attrsOf types.anything;
            default = { };
            description = ''
              Additional settings merged into settings.json.
              These override the defaults set by this module.
              See https://github.com/transmission/transmission/blob/main/docs/Editing-Configuration-Files.md
            '';
          };
        };
      };
      default = { };
      description = "Transmission configuration.";
    };
  };

  config = mkIf cfg.enable {
    # Define the Transmission service
    services.transmission = {
      command = "${cfg.package}/bin/transmission-daemon";
      args = [
        "--foreground"
        "--config-dir"
        cfg.home
      ];
      restartPolicy = "always";

      # Port contracts
      ports = {
        rpc = {
          port = cfg.settings.rpcPort;
          protocol = "tcp";
          transport = "http";
          hostname = null;
          path = "/";
          internal = true;
          openFirewall = cfg.openRPCPort;
          tls = {
            enable = false;
            forceRedirect = true;
            acme = false;
          };
          healthCheck = {
            path = null;
            interval = 30;
          };
        };
        peer-tcp = {
          port = cfg.settings.peerPort;
          protocol = "tcp";
          transport = "tcp";
          hostname = null;
          path = "/";
          internal = false;
          openFirewall = cfg.openFirewall;
          tls = {
            enable = false;
            forceRedirect = true;
            acme = false;
          };
          healthCheck = {
            path = null;
            interval = 30;
          };
        };
        peer-udp = {
          port = cfg.settings.peerPort;
          protocol = "udp";
          transport = "udp";
          hostname = null;
          path = "/";
          internal = false;
          openFirewall = cfg.openFirewall;
          tls = {
            enable = false;
            forceRedirect = true;
            acme = false;
          };
          healthCheck = {
            path = null;
            interval = 30;
          };
        };
      };

      environment = {
        TRANSMISSION_HOME = cfg.home;
      };

      # Systemd-specific options
      systemd = {
        after = [
          "network.target"
          "local-fs.target"
        ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig.ExecStartPre = "+${writeSettings}";
      };
    };

    # Create transmission user and group
    users.users.${cfg.user} = {
      isSystemUser = true;
      uid = mkIf (cfg.user == "transmission") (mkDefault config.ids.uids.transmission);
      homeDirectory = cfg.home;
      group = cfg.group;
      description = "Transmission BitTorrent daemon user";
    };
    users.groups.${cfg.group}.gid = mkIf (cfg.group == "transmission") (
      mkDefault config.ids.gids.transmission
    );

    # Add transmission CLI tools to system packages
    environment.systemPackages = [ cfg.package ];

    # Created before the unit starts; settings.json is written by ExecStartPre
    tmpfiles.rules = [
      {
        type = "directory";
        path = cfg.home;
        mode = "0750";
        inherit (cfg) user group;
      }
    ]
    ++ map (dir: {
      type = "directory";
      path = dir;
      inherit (cfg) user group;
      mode = cfg.downloadDirPermissions;
    }) downloadDirs;
  };
}
