# RethinkDB distributed document database
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.rethinkdb;
  rethinkdb = pkgs.rethinkdb;
in

{
  options.services.rethinkdb = {
    enable = mkEnableOption "RethinkDB server";

    user = mkOption {
      type = types.str;
      default = "rethinkdb";
      description = "User account under which RethinkDB runs.";
    };

    group = mkOption {
      type = types.str;
      default = "rethinkdb";
      description = "Group which rethinkdb user belongs to.";
    };

    dbpath = mkOption {
      type = types.str;
      default = "/var/db/rethinkdb";
      description = "Location where RethinkDB stores its data, 1 data directory per instance.";
    };

    pidpath = mkOption {
      type = types.str;
      default = "/run/rethinkdb";
      description = "Location where each instance's pid file is located.";
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = [ rethinkdb ];

    systemd.services.rethinkdb = {
      description = "RethinkDB server";

      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];

      serviceConfig = {
        # TODO: abstract away 'default', which is a per-instance directory name
        #       allowing end user of this module to provide multiple instances,
        #       and associated directory per instance
        ExecStart = "${rethinkdb}/bin/rethinkdb -d ${cfg.dbpath}/default";
        ExecReload = "${pkgs.coreutils}/bin/kill -HUP $MAINPID";
        User = cfg.user;
        Group = cfg.group;
        PIDFile = "${cfg.pidpath}/default.pid";
        PermissionsStartOnly = true;
      };

      preStart = ''
        if ! test -e ${cfg.dbpath}; then
            install -d -m0755 -o ${cfg.user} -g ${cfg.group} ${cfg.dbpath}
            install -d -m0755 -o ${cfg.user} -g ${cfg.group} ${cfg.dbpath}/default
            chown -R ${cfg.user}:${cfg.group} ${cfg.dbpath}
        fi
        if ! test -e "${cfg.pidpath}/default.pid"; then
            install -D -o ${cfg.user} -g ${cfg.group} /dev/null "${cfg.pidpath}/default.pid"
        fi
      '';
    };

    users.users.rethinkdb = mkIf (cfg.user == "rethinkdb") {
      description = "RethinkDB server user";
      isSystemUser = true;
      group = cfg.group;
      uid = mkDefault config.ids.uids.rethinkdb;
    };

    users.groups.rethinkdb = mkIf (cfg.group == "rethinkdb") {
      gid = mkDefault config.ids.gids.rethinkdb;
    };
  };
}
