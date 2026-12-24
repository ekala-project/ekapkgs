# SurrealDB document-graph database
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.surrealdb;
in

{
  options.services.surrealdb = {
    enable = mkEnableOption "SurrealDB, a scalable, distributed, collaborative, document-graph database, for the realtime web";

    package = mkPackageOption pkgs "surrealdb" { };

    dbPath = mkOption {
      type = types.str;
      description = ''
        The path that surrealdb will write data to. Use null for in-memory.
        Can be one of "memory", "rocksdb://:path", "surrealkv://:path", "tikv://:addr", "fdb://:addr".
      '';
      default = "rocksdb:///var/lib/surrealdb/";
      example = "memory";
    };

    host = mkOption {
      type = types.str;
      description = ''
        The host that surrealdb will connect to.
      '';
      default = "127.0.0.1";
      example = "127.0.0.1";
    };

    port = mkOption {
      type = types.port;
      description = ''
        The port that surrealdb will connect to.
      '';
      default = 8000;
      example = 8000;
    };

    extraFlags = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [
        "--allow-all"
        "--user"
        "root"
        "--pass"
        "root"
      ];
      description = ''
        Specify a list of additional command line flags.
      '';
    };
  };

  config = mkIf cfg.enable {
    # Used to connect to the running service
    environment.systemPackages = [ cfg.package ];

    systemd.services.surrealdb = {
      description = "A scalable, distributed, collaborative, document-graph database, for the realtime web";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];

      serviceConfig = {
        ExecStart = "${cfg.package}/bin/surreal start --bind ${cfg.host}:${toString cfg.port} ${concatStringsSep " " cfg.extraFlags} -- ${cfg.dbPath}";
        DynamicUser = true;
        Restart = "on-failure";
        StateDirectory = "surrealdb";
        CapabilityBoundingSet = "";
        NoNewPrivileges = true;
        PrivateTmp = true;
        ProtectHome = true;
        ProtectClock = true;
        ProtectProc = "noaccess";
        ProcSubset = "pid";
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectControlGroups = true;
        ProtectHostname = true;
        RestrictSUIDSGID = true;
        RestrictRealtime = true;
        RestrictNamespaces = true;
        LockPersonality = true;
        RemoveIPC = true;
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
        ];
      };
    };
  };
}
