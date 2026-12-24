# OpenTSDB time series database on HBase
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.opentsdb;

  configFile = pkgs.writeText "opentsdb.conf" cfg.config;

  # services.hbase-standalone is a separate module; fall back to the
  # default package when it is not part of the system.
  hbasePackage = config.services.hbase-standalone.package or pkgs.hbase;

in
{

  ###### interface

  options = {

    services.opentsdb = {

      enable = lib.mkEnableOption "OpenTSDB";

      package = lib.mkPackageOption pkgs "opentsdb" { };

      user = lib.mkOption {
        type = lib.types.str;
        default = "opentsdb";
        description = ''
          User account under which OpenTSDB runs.
        '';
      };

      group = lib.mkOption {
        type = lib.types.str;
        default = "opentsdb";
        description = ''
          Group account under which OpenTSDB runs.
        '';
      };

      port = lib.mkOption {
        type = lib.types.port;
        default = 4242;
        description = ''
          Which port OpenTSDB listens on.
        '';
      };

      config = lib.mkOption {
        type = lib.types.lines;
        default = ''
          tsd.core.auto_create_metrics = true
          tsd.http.request.enable_chunked  = true
        '';
        description = ''
          The contents of OpenTSDB's configuration file
        '';
      };

    };

  };

  ###### implementation

  config = lib.mkIf config.services.opentsdb.enable {

    systemd.services.opentsdb = {
      description = "OpenTSDB Server";
      wantedBy = [ "multi-user.target" ];
      requires = [ "hbase.service" ];

      environment.JAVA_HOME = "${pkgs.jre}";
      path = [ pkgs.gnuplot ];

      preStart = ''
        COMPRESSION=NONE HBASE_HOME=${hbasePackage} ${cfg.package}/share/opentsdb/tools/create_table.sh
      '';

      serviceConfig = {
        PermissionsStartOnly = true;
        User = cfg.user;
        Group = cfg.group;
        ExecStart = "${cfg.package}/bin/tsdb tsd --staticroot=${cfg.package}/share/opentsdb/static --cachedir=/tmp/opentsdb --port=${toString cfg.port} --config=${configFile}";
      };
    };

    users.users.opentsdb = {
      description = "OpenTSDB Server user";
      isSystemUser = true;
      group = "opentsdb";
      uid = lib.mkDefault config.ids.uids.opentsdb;
    };

    users.groups.opentsdb.gid = lib.mkDefault config.ids.gids.opentsdb;

  };
}
