# Redis in-memory data store
#
# The top-level `services.redis.*` options configure the default instance
# (`redis.service`, data in /var/lib/redis). Additional instances are
# declared under `services.redis.servers.<name>` and run as
# `redis-<name>.service` with their own data and runtime directories.
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.redis;

  portContractType =
    types.submodule
      (import ../../../../services/lib/types.nix { inherit lib; }).portContract;

  mkValueString =
    value:
    if value == true then
      "yes"
    else if value == false then
      "no"
    else
      toString value;

  # Settings shared by the default instance and named servers. `name` is null
  # for the default instance; named servers default to a unix socket only.
  settingsModule =
    name:
    let
      runDir = if name == null then "/run/redis" else "/run/redis-${name}";
    in
    {
      options = {
        port = mkOption {
          type = types.port;
          default = if name == null then 6379 else 0;
          defaultText = if name == null then "6379" else "0 (unix socket only)";
          description = "TCP port for Redis to listen on. Set to 0 to disable TCP.";
        };

        bind = mkOption {
          type = types.str;
          default = "127.0.0.1";
          example = "0.0.0.0";
          description = ''
            Interface to bind to.
            Use "0.0.0.0" to listen on all interfaces.
          '';
        };

        unixSocket = mkOption {
          type = types.nullOr types.str;
          default = "${runDir}/redis.sock";
          defaultText = "${if name == null then "/run/redis" else "/run/redis-<name>"}/redis.sock";
          description = "Path to Unix socket. null disables Unix socket.";
        };

        unixSocketPerm = mkOption {
          type = types.int;
          default = 660;
          description = "Permissions for the Unix socket.";
        };

        maxMemory = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "256mb";
          description = ''
            Maximum memory Redis will use. null means no limit.
            Supports suffixes: kb, mb, gb.
          '';
        };

        maxMemoryPolicy = mkOption {
          type = types.enum [
            "volatile-lru"
            "allkeys-lru"
            "volatile-lfu"
            "allkeys-lfu"
            "volatile-random"
            "allkeys-random"
            "volatile-ttl"
            "noeviction"
          ];
          default = "noeviction";
          description = "Eviction policy when maxMemory is reached.";
        };

        databases = mkOption {
          type = types.int;
          default = 16;
          description = "Number of databases.";
        };

        maxClients = mkOption {
          type = types.int;
          default = 10000;
          description = "Maximum number of connected clients.";
        };

        logLevel = mkOption {
          type = types.enum [
            "debug"
            "verbose"
            "notice"
            "warning"
          ];
          default = "notice";
          description = "Server verbosity level.";
        };

        save = mkOption {
          type = types.listOf (types.listOf types.int);
          default = [
            [
              900
              1
            ]
            [
              300
              10
            ]
            [
              60
              10000
            ]
          ];
          description = ''
            RDB persistence schedule. Each element is [seconds changes].
            Set to empty list to disable RDB persistence.
          '';
          example = [
            [
              3600
              1
            ]
            [
              300
              100
            ]
          ];
        };

        appendOnly = mkOption {
          type = types.bool;
          default = false;
          description = "Whether to enable append-only file (AOF) persistence.";
        };

        appendFsync = mkOption {
          type = types.enum [
            "always"
            "everysec"
            "no"
          ];
          default = "everysec";
          description = "How often to fsync the AOF log.";
        };

        requirePassFile = mkOption {
          type = types.nullOr types.path;
          default = null;
          example = "/run/secrets/redis-password";
          description = ''
            Path to file containing the Redis password.
            The file is read at activation and the password is injected
            into the runtime configuration, avoiding storage in the nix store.
          '';
        };

        masterAuthFile = mkOption {
          type = types.nullOr types.path;
          default = null;
          example = "/run/secrets/redis-master-password";
          description = ''
            Path to a file containing the password of the master this
            instance replicates from (`masterauth`). Injected into the
            runtime configuration at activation, like {option}`requirePassFile`.
          '';
        };

        sentinelMasterName = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "mymaster";
          description = ''
            Name of the monitored master used for `sentinel auth-pass`.
            Must be set together with {option}`sentinelAuthPassFile`. Only
            meaningful when running as a sentinel (`extraParams = [ "--sentinel" ]`).
          '';
        };

        sentinelAuthPassFile = mkOption {
          type = types.nullOr types.path;
          default = null;
          example = "/run/secrets/redis-sentinel-password";
          description = ''
            Path to a file containing the password the sentinel uses to
            authenticate to {option}`sentinelMasterName`
            (`sentinel auth-pass <master> <password>`).
          '';
        };

        slowLogSlowerThan = mkOption {
          type = types.int;
          default = 10000;
          description = "Log queries slower than this many microseconds.";
        };

        slowLogMaxLen = mkOption {
          type = types.int;
          default = 128;
          description = "Maximum number of slow log entries.";
        };

        extraConfig = mkOption {
          type = types.lines;
          default = "";
          description = "Extra configuration appended to redis.conf.";
        };
      };
    };

  extraParamsOption = mkOption {
    type = types.listOf types.str;
    default = [ ];
    example = [ "--sentinel" ];
    description = "Extra command-line arguments passed to redis-server after the config file.";
  };

  # Normalised view of every enabled instance, keyed by unit name. The default
  # instance keeps the historical names (redis.service, /var/lib/redis,
  # /run/redis).
  namedInstances = mapAttrs' (
    name: srv:
    nameValuePair "redis-${name}" {
      displayName = name;
      inherit (srv)
        dataDir
        settings
        user
        extraParams
        ;
      runDir = "/run/redis-${name}";
    }
  ) (filterAttrs (_: srv: srv.enable) cfg.servers);

  defaultInstance = {
    displayName = "default";
    inherit (cfg)
      dataDir
      settings
      user
      extraParams
      ;
    runDir = "/run/redis";
  };

  instances = optionalAttrs cfg.enable { redis = defaultInstance; } // namedInstances;

  redisServer = "${cfg.package}/bin/${cfg.package.serverBin or "redis-server"}";
  redisArgs = inst: [ "${inst.dataDir}/redis.conf" ] ++ inst.extraParams;

  mkRedisConf =
    serviceName: inst:
    let
      s = inst.settings;
    in
    pkgs.writeText "${serviceName}.conf" ''
      # Generated by ekaos redis module

      # Network
      bind ${s.bind}
      port ${toString s.port}
      ${optionalString (s.unixSocket != null) ''
        unixsocket ${s.unixSocket}
        unixsocketperm ${toString s.unixSocketPerm}
      ''}

      # General
      daemonize no
      loglevel ${s.logLevel}
      logfile ""
      syslog-enabled yes
      syslog-ident ${serviceName}
      databases ${toString s.databases}
      maxclients ${toString s.maxClients}

      # Memory
      ${optionalString (s.maxMemory != null) ''
        maxmemory ${s.maxMemory}
        maxmemory-policy ${s.maxMemoryPolicy}
      ''}

      # RDB Persistence
      ${
        if s.save == [ ] then
          ''save ""''
        else
          concatMapStringsSep "\n" (e: "save ${toString (elemAt e 0)} ${toString (elemAt e 1)}") s.save
      }
      dbfilename dump.rdb
      dir ${inst.dataDir}

      # AOF Persistence
      appendonly ${mkValueString s.appendOnly}
      appendfsync ${s.appendFsync}

      # Slow log
      slowlog-log-slower-than ${toString s.slowLogSlowerThan}
      slowlog-max-len ${toString s.slowLogMaxLen}

      ${s.extraConfig}
    '';

  # Shell snippet appending a secret read from `file` to the runtime config.
  appendSecret =
    conf: file: prefix:
    optionalString (file != null) ''
      if [ -f ${escapeShellArg file} ]; then
        printf '%s %s\n' ${escapeShellArg prefix} "$(cat ${escapeShellArg file})" >> ${conf}
      fi
    '';

  mkActivation =
    serviceName: inst:
    let
      s = inst.settings;
      conf = "${inst.dataDir}/redis.conf";
    in
    ''
      # ${serviceName}: data directory
      mkdir -p ${inst.dataDir}
      chown ${inst.user}:${inst.user} ${inst.dataDir}
      chmod 700 ${inst.dataDir}

      # ${serviceName}: runtime directory
      mkdir -p ${inst.runDir}
      chown ${inst.user}:${inst.user} ${inst.runDir}
      chmod 750 ${inst.runDir}

      # ${serviceName}: runtime config (secrets are read from files here)
      cp ${mkRedisConf serviceName inst} ${conf}
      chmod 600 ${conf}
      ${appendSecret conf s.requirePassFile "requirepass"}
      ${appendSecret conf s.masterAuthFile "masterauth"}
      ${appendSecret conf s.sentinelAuthPassFile "sentinel auth-pass ${toString s.sentinelMasterName}"}
      chown ${inst.user}:${inst.user} ${conf}
    '';

  unitOrdering = {
    after = [
      "network.target"
      "local-fs.target"
    ];
    wantedBy = [ "multi-user.target" ];
  };

in

{
  options.services.redis = {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to enable the default Redis instance (`redis.service`).";
    };

    description = mkOption {
      type = types.str;
      default = "Redis Server";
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
      default = "redis";
      description = ''
        User to run the default instance as. Also the default user of
        named servers; this user and its group are created automatically.
      '';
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
      type = types.attrsOf portContractType;
      default = { };
      description = "Port contracts for this service.";
    };

    package = mkOption {
      type = types.package;
      default = pkgs.redis;
      description = "Redis package to use (shared by all instances).";
    };

    dataDir = mkOption {
      type = types.str;
      default = "/var/lib/redis";
      description = "Data directory for Redis persistence.";
    };

    extraParams = extraParamsOption;

    settings = mkOption {
      type = types.submodule (settingsModule null);
      default = { };
      description = "Redis configuration.";
    };

    servers = mkOption {
      type = types.attrsOf (
        types.submodule (
          { name, ... }:
          {
            options = {
              enable = mkEnableOption "the Redis server `redis-${name}`";

              user = mkOption {
                type = types.str;
                default = cfg.user;
                defaultText = literalExpression "config.services.redis.user";
                description = ''
                  User to run this instance as. Users other than
                  {option}`services.redis.user` must be created separately.
                '';
              };

              dataDir = mkOption {
                type = types.str;
                default = "/var/lib/redis-${name}";
                defaultText = "/var/lib/redis-<name>";
                description = "Data directory for this instance.";
              };

              extraParams = extraParamsOption;

              settings = mkOption {
                type = types.submodule (settingsModule name);
                default = { };
                description = "Redis configuration for this instance.";
              };
            };
          }
        )
      );
      default = { };
      example = literalExpression ''
        {
          cache.enable = true;   # redis-cache.service, /run/redis-cache/redis.sock
          queue = {
            enable = true;
            settings.port = 6380;
          };
        }
      '';
      description = ''
        Additional Redis instances. Each runs as `redis-<name>.service` with
        data in `/var/lib/redis-<name>` and, by default, only a unix socket
        at `/run/redis-<name>/redis.sock`.
      '';
    };
  };

  config = mkIf (instances != { }) {
    # Default instance: the cross-platform service interface.
    services.redis = mkIf cfg.enable {
      command = redisServer;
      args = redisArgs defaultInstance;
      restartPolicy = "always";

      ports = mkIf (cfg.settings.port != 0) {
        redis = {
          port = cfg.settings.port;
          protocol = "tcp";
          transport = "tcp";
          internal = cfg.settings.bind == "127.0.0.1";
          openFirewall = cfg.settings.bind != "127.0.0.1";
        };
      };

      systemd = unitOrdering;
    };

    # Named servers. `services.<name>` keys cannot depend on
    # `config.services.redis.servers` (infinite recursion), so, like other
    # multi-instance modules, these are declared as systemd units.
    systemd.services = mapAttrs (
      _: inst:
      unitOrdering
      // {
        description = "Redis Server (${inst.displayName})";
        serviceConfig = {
          ExecStart = escapeShellArgs ([ redisServer ] ++ redisArgs inst);
          User = inst.user;
          Group = inst.user;
          Restart = "always";
        };
      }
    ) namedInstances;

    networking.firewall.allowedTCPPorts = concatLists (
      mapAttrsToList (
        _: inst: optional (inst.settings.port != 0 && inst.settings.bind != "127.0.0.1") inst.settings.port
      ) namedInstances
    );

    assertions = concatLists (
      mapAttrsToList (serviceName: inst: [
        {
          assertion =
            (inst.settings.sentinelMasterName == null) == (inst.settings.sentinelAuthPassFile == null);
          message = "${serviceName}: settings.sentinelMasterName and settings.sentinelAuthPassFile must be set together.";
        }
      ]) instances
    );

    # Create redis user and group
    users.users.${cfg.user} = {
      isSystemUser = true;
      uid = mkDefault config.ids.uids.redis;
      homeDirectory = mkDefault cfg.dataDir;
      group = cfg.user;
      description = "Redis server user";
    };
    users.groups.${cfg.user}.gid = mkDefault config.ids.gids.redis;

    # Add redis-cli to system packages
    environment.systemPackages = [ cfg.package ];

    # Initialize data directories and runtime configuration
    system.activationScripts.redis = stringAfter [ "etc" "users" ] (
      concatStringsSep "\n" (mapAttrsToList mkActivation instances)
    );
  };
}
