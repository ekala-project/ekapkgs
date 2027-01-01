# PostgreSQL database server
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.postgresql;

  # PostgreSQL with the configured extensions. The package is patched to
  # resolve its share/lib directories relative to the (symlinked) binary, so a
  # plain buildEnv is enough to make extensions visible to the server.
  extensions = cfg.extensions cfg.package.pkgs;
  finalPackage =
    if extensions == [ ] then
      cfg.package
    else
      pkgs.buildEnv {
        name = "${cfg.package.pname}-and-plugins-${cfg.package.version}";
        paths = extensions ++ [
          cfg.package
          (getMan cfg.package)
        ];
        pathsToLink = [
          "/"
          "/bin"
          "/share/postgresql/extension"
          "/share/postgresql/timezonesets"
          "/share/postgresql/tsearch_data"
        ];
        passthru = {
          inherit (cfg.package) pkgs psqlSchema version;
          installedExtensions = extensions;
        };
      };

  # Generate pg_hba.conf. Rules from `authentication` come first: pg_hba.conf
  # is first-match, so they take precedence over the built-in defaults.
  pgHbaConf = pkgs.writeText "pg_hba.conf" ''
    ${cfg.authentication}
    # TYPE  DATABASE        USER            ADDRESS                 METHOD
    local   all             all                                     ${cfg.settings.authentication.local}
    host    all             all             127.0.0.1/32            ${cfg.settings.authentication.host}
    host    all             all             ::1/128                 ${cfg.settings.authentication.host}
    ${cfg.settings.authentication.extraRules}
  '';

  pgIdentConf = pkgs.writeText "pg_ident.conf" cfg.identMap;

  # Generate postgresql.conf
  pgConf = pkgs.writeText "postgresql.conf" ''
    # Connection settings
    listen_addresses = '${cfg.settings.listenAddresses}'
    port = ${toString cfg.settings.port}
    max_connections = ${toString cfg.settings.maxConnections}

    # Data directory
    data_directory = '${cfg.dataDir}'

    # Authentication
    hba_file = '${pgHbaConf}'
    ${optionalString (cfg.identMap != "") "ident_file = '${pgIdentConf}'"}

    # Logging
    log_destination = '${cfg.settings.logDestination}'
    logging_collector = ${if cfg.settings.logDestination == "csvlog" then "on" else "off"}

    # Memory
    shared_buffers = '${cfg.settings.sharedBuffers}'
    work_mem = '${cfg.settings.workMem}'

    # WAL
    wal_level = '${cfg.settings.walLevel}'

    ${cfg.settings.extraConfig}
  '';

  port = toString cfg.settings.port;

  # Quote a name as an SQL identifier / string literal.
  sqlIdent = name: ''"${replaceStrings [ ''"'' ] [ ''""'' ] name}"'';
  sqlLit = name: "'${replaceStrings [ "'" ] [ "''" ] name}'";

in

{
  options.services.postgresql = {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to enable the PostgreSQL database server.";
    };

    description = mkOption {
      type = types.str;
      default = "PostgreSQL Database Server";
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
      default = "postgres";
      description = "User to run PostgreSQL as.";
    };

    restartPolicy = mkOption {
      type = types.str;
      default = "always";
      description = "Restart policy.";
    };

    postStart = mkOption {
      type = types.lines;
      default = "";
      internal = true;
      description = "Post-start script (set automatically).";
    };

    systemd = mkOption {
      type = types.attrsOf types.anything;
      default = { };
      description = "Systemd-specific options.";
    };

    ports = mkOption {
      type = types.attrsOf (
        types.submodule (import ../../../../services/lib/types.nix { inherit lib; }).portContract
      );
      default = { };
      description = "Port contracts for this service.";
    };

    package = mkOption {
      type = types.package;
      default = pkgs.postgresql;
      description = "PostgreSQL package to use.";
    };

    extensions = mkOption {
      type = with types; coercedTo (listOf path) (path: _ignorePg: path) (functionTo (listOf path));
      default = _: [ ];
      example = literalExpression "ps: with ps; [ postgis pgvector ]";
      description = ''
        PostgreSQL extensions to install alongside the server. Takes a list
        of packages or a function receiving the extension scope of
        {option}`package` (`package.pkgs`).
      '';
    };

    finalPackage = mkOption {
      type = types.package;
      readOnly = true;
      default = finalPackage;
      defaultText = "config.services.postgresql.package with config.services.postgresql.extensions";
      description = "The PostgreSQL package with {option}`extensions` included (read-only).";
    };

    authentication = mkOption {
      type = types.lines;
      default = "";
      example = ''
        local   all  all                peer map=superuser_map
        hostssl app  app  10.0.0.0/8    scram-sha-256
      '';
      description = ''
        pg_hba.conf rules placed *before* the default rules generated from
        {option}`settings.authentication`. pg_hba.conf is first-match, so
        these rules take precedence over the defaults (unlike
        {option}`settings.authentication.extraRules`, which is appended
        after them).
      '';
    };

    identMap = mkOption {
      type = types.lines;
      default = "";
      example = ''
        superuser_map  root      postgres
        superuser_map  postgres  postgres
      '';
      description = ''
        User name maps written to pg_ident.conf (`MAPNAME SYSTEM-USERNAME
        PG-USERNAME`), referenced from pg_hba.conf rules with `map=`.
        pg_ident.conf is only configured when this is non-empty.
      '';
    };

    initdbArgs = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [
        "--data-checksums"
        "--encoding=UTF8"
        "--locale=C.UTF-8"
      ];
      description = ''
        Extra arguments passed to `initdb` when the data directory is first
        initialised. Changing this has no effect on an existing cluster.
      '';
    };

    dataDir = mkOption {
      type = types.str;
      default = "/var/lib/postgresql/${cfg.package.psqlSchema}";
      defaultText = "/var/lib/postgresql/<version>";
      description = "Data directory for PostgreSQL.";
    };

    settings = mkOption {
      type = types.submodule {
        options = {
          port = mkOption {
            type = types.port;
            default = 5432;
            description = "Port for PostgreSQL to listen on.";
          };

          listenAddresses = mkOption {
            type = types.str;
            default = "localhost";
            example = "*";
            description = "Addresses to listen on. '*' for all interfaces.";
          };

          maxConnections = mkOption {
            type = types.int;
            default = 100;
            description = "Maximum number of concurrent connections.";
          };

          sharedBuffers = mkOption {
            type = types.str;
            default = "128MB";
            description = "Amount of memory for shared buffers.";
          };

          workMem = mkOption {
            type = types.str;
            default = "4MB";
            description = "Amount of memory for internal sort operations.";
          };

          walLevel = mkOption {
            type = types.enum [
              "minimal"
              "replica"
              "logical"
            ];
            default = "replica";
            description = "WAL level for replication and recovery.";
          };

          logDestination = mkOption {
            type = types.enum [
              "stderr"
              "csvlog"
              "syslog"
            ];
            default = "stderr";
            description = "Where to send log output.";
          };

          authentication = {
            local = mkOption {
              type = types.str;
              default = "peer";
              example = "md5";
              description = "Authentication method for local (Unix socket) connections.";
            };

            host = mkOption {
              type = types.str;
              default = "md5";
              example = "scram-sha-256";
              description = "Authentication method for TCP/IP connections.";
            };

            extraRules = mkOption {
              type = types.lines;
              default = "";
              example = "host mydb myuser 10.0.0.0/8 md5";
              description = "Additional pg_hba.conf rules.";
            };
          };

          extraConfig = mkOption {
            type = types.lines;
            default = "";
            description = "Extra postgresql.conf settings.";
          };
        };
      };
      default = { };
      description = "PostgreSQL configuration.";
    };

    initialScript = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = "SQL script to run on first initialization.";
    };

    ensureDatabases = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [
        "myapp"
        "gitea"
      ];
      description = "Databases to create, if missing, once the server has started.";
    };

    ensureUsers = mkOption {
      type = types.listOf (
        types.submodule {
          options = {
            name = mkOption {
              type = types.str;
              description = "User name.";
            };
            ensureDBOwnership = mkOption {
              type = types.bool;
              default = false;
              description = "Make the user the owner of the database with the same name (which must be listed in ensureDatabases).";
            };
          };
        }
      );
      default = [ ];
      description = "Login roles to create, if missing, once the server has started.";
    };
  };

  config = mkIf cfg.enable {
    # Define the PostgreSQL service
    services.postgresql = {
      command = "${finalPackage}/bin/postgres";
      args = [
        "-D"
        cfg.dataDir
        "-c"
        "config_file=${pgConf}"
      ];
      restartPolicy = "always";

      ports.postgresql = {
        port = cfg.settings.port;
        protocol = "tcp";
        transport = "tcp";
        internal = cfg.settings.listenAddresses == "localhost";
        openFirewall = cfg.settings.listenAddresses != "localhost";
      };

      # ExecStartPost runs as cfg.user, so psql connects over the Unix
      # socket with peer authentication as the superuser created by initdb.
      postStart = mkIf (cfg.ensureDatabases != [ ] || cfg.ensureUsers != [ ]) ''
        PSQL="${finalPackage}/bin/psql --port=${port} -X -v ON_ERROR_STOP=1 -tA"

        # The service is Type=simple, so wait until the server accepts connections.
        while ! ${finalPackage}/bin/pg_isready -q --port=${port}; do
          sleep 0.1
        done

        ${concatMapStrings (db: ''
          $PSQL -d postgres -c ${escapeShellArg "SELECT 1 FROM pg_database WHERE datname = ${sqlLit db}"} \
            | ${pkgs.grep}/bin/grep -q 1 \
            || $PSQL -d postgres -c ${escapeShellArg "CREATE DATABASE ${sqlIdent db}"}
        '') cfg.ensureDatabases}

        ${concatMapStrings (user: ''
          $PSQL -d postgres -c ${escapeShellArg "SELECT 1 FROM pg_roles WHERE rolname = ${sqlLit user.name}"} \
            | ${pkgs.grep}/bin/grep -q 1 \
            || $PSQL -d postgres -c ${escapeShellArg "CREATE ROLE ${sqlIdent user.name} LOGIN"}
          ${optionalString user.ensureDBOwnership ''
            $PSQL -d postgres -c ${escapeShellArg "ALTER DATABASE ${sqlIdent user.name} OWNER TO ${sqlIdent user.name}"}
          ''}
        '') cfg.ensureUsers}
      '';

      systemd = {
        after = [
          "network.target"
          "local-fs.target"
        ];
        wantedBy = [ "multi-user.target" ];
        # The package's default unix_socket_directories is /run/postgresql;
        # the server cannot create its socket (and psql cannot connect)
        # unless that directory exists and is owned by cfg.user.
        serviceConfig.RuntimeDirectory = "postgresql";
      };
    };

    assertions = map (user: {
      assertion = user.ensureDBOwnership -> elem user.name cfg.ensureDatabases;
      message = "services.postgresql.ensureUsers: ensureDBOwnership for '${user.name}' requires '${user.name}' in services.postgresql.ensureDatabases.";
    }) cfg.ensureUsers;

    # Create postgres user and group
    users.users.${cfg.user} = {
      isSystemUser = true;
      uid = mkDefault config.ids.uids.postgres;
      homeDirectory = cfg.dataDir;
      group = cfg.user;
      description = "PostgreSQL server user";
    };
    users.groups.${cfg.user}.gid = mkDefault config.ids.gids.postgres;

    # Initialize database and ensure databases/users
    system.activationScripts.postgresql =
      stringAfter
        [
          "etc"
          "users"
        ]
        ''
          # Create data directory
          mkdir -p ${cfg.dataDir}
          chown ${cfg.user}:${cfg.user} ${cfg.dataDir}
          chmod 700 ${cfg.dataDir}

          # Initialize database if not already done
          if [ ! -f ${cfg.dataDir}/PG_VERSION ]; then
            echo "Initializing PostgreSQL database..."
            su -s /bin/sh ${cfg.user} -c ${escapeShellArg "${finalPackage}/bin/initdb ${
              escapeShellArgs (
                [
                  "-D"
                  cfg.dataDir
                ]
                ++ cfg.initdbArgs
              )
            }"}

            ${optionalString (cfg.initialScript != null) ''
              echo "Running initial script..."
              su -s /bin/sh ${cfg.user} -c '${finalPackage}/bin/pg_ctl -D ${cfg.dataDir} -w start'
              su -s /bin/sh ${cfg.user} -c '${finalPackage}/bin/psql -f ${cfg.initialScript}'
              su -s /bin/sh ${cfg.user} -c '${finalPackage}/bin/pg_ctl -D ${cfg.dataDir} -w stop'
            ''}
          fi
        '';

    environment.systemPackages = [ finalPackage ];
  };
}
