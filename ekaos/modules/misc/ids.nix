# Static user and group ids for the accounts ekaos modules create
#
# Normal users get an id allocated at activation, but a system account's
# id is fixed in the configuration: it is the same on every machine, and
# the service's files may exist before the account does (in an image, or
# state copied from another host).
#
# Numbers are NixOS's where it has (or had) one, so state moved from a
# NixOS machine keeps its ownership. Ids NixOS never assigned are taken
# from 900 upward, above everything NixOS uses below 1000.
{ lib, ... }:

{
  options.ids = {
    uids = lib.mkOption {
      type = lib.types.attrsOf lib.types.int;
      internal = true;
      description = "The user ids used by ekaos modules.";
    };

    gids = lib.mkOption {
      type = lib.types.attrsOf lib.types.int;
      internal = true;
      description = "The group ids used by ekaos modules.";
    };
  };

  config.ids = {
    uids = {
      gpsd = 23; # NixOS's
      polkituser = 28; # NixOS's
      bind = 53; # NixOS's, before it went dynamic
      scanner = 59; # NixOS's
      transmission = 70; # NixOS's
      postgres = 71;
      nix-ssh = 104; # NixOS's, before it went dynamic
      gdm = 132; # NixOS's
      dnsmasq = 141; # NixOS's, before it went dynamic
      tss = 176; # NixOS's, before it went dynamic
      redis = 181; # NixOS's, before it went dynamic
      plex = 193; # NixOS's
      grafana = 196; # NixOS's
      nm-openvpn = 217; # NixOS's
      syncthing = 237; # NixOS's
      caddy = 239; # NixOS's
      prometheus = 255; # NixOS's
      ipfs = 261; # NixOS's
      unbound = 900;
      fwupd-refresh = 901;
      lp = 902; # NixOS's 4 is messagebus here
      jackaudio = 903;
      lightdm = 904; # NixOS's 174 is the input group here
      colord = 905;
      gnome-remote-desktop = 906;
      bluealsa = 907;
      ollama = 908;
      ekapkgs = 909;
      geoclue = 910;
      node-exporter = 9100; # what services.prometheus-node-exporter uses
      # Ported NixOS service modules
      nagios = 11; # NixOS's
      tor = 35; # NixOS's
      clamav = 51; # NixOS's
      wwwrun = 54; # NixOS's
      lighttpd = 77; # NixOS's
      bacula = 81; # NixOS's
      mysql = 84; # NixOS's
      firebird = 95; # NixOS's
      munin = 102; # NixOS's
      influxdb = 125; # NixOS's
      hbase = 158; # NixOS's
      opentsdb = 159; # NixOS's
      uwsgi = 201; # NixOS's
      telegraf = 256; # NixOS's
      mighttpd2 = 285; # NixOS's
      monetdb = 290; # NixOS's
      restic = 291; # NixOS's
      cfssl = 299; # NixOS's
      cassandra = 300; # NixOS's
      kapacitor = 308; # NixOS's
      cockroachdb = 313; # NixOS's
      hitch = 950;
      traefik = 951;
      etcd = 952;
      pgbouncer = 953;
      memcached = 954;
      neo4j = 955;
      openldap = 956;
      rethinkdb = 957;
      loki = 958;
      "_tuptime" = 959;
      vnstatd = 960;
      "zabbix-agent" = 961;
      mysqlbackup = 962;
      "oauth2-proxy" = 963;
      vaultwarden = 964;
      btrbk = 965;
      pgbackrest = 966;
      crowdsec = 967;
      munge = 968;
      reaction = 969;
      acme = 978; # NixOS has no static uid
    };

    # lp, audio and the other base groups are builtins in users-groups.nix
    gids = {
      jackaudio = 17; # NixOS's
      polkituser = 28; # NixOS leaves the group dynamic
      bind = 53;
      scanner = 59;
      transmission = 70;
      postgres = 71;
      docker = 131;
      gdm = 132;
      dnsmasq = 141;
      tss = 176;
      redis = 181;
      plex = 193;
      grafana = 196; # NixOS leaves the group dynamic; reuse the uid
      networkmanager = 57;
      nm-openvpn = 217;
      syncthing = 237;
      caddy = 239;
      prometheus = 255;
      ipfs = 261;
      unbound = 900;
      fwupd-refresh = 901;
      libvirt = 902;
      i2c = 903;
      lightdm = 904;
      colord = 905;
      gnome-remote-desktop = 906;
      ollama = 908;
      ekapkgs = 909;
      geoclue = 910;
      uinput = 930;
      ftdi = 931;
      jlink = 932;
      msr = 933;
      sev = 934;
      sev-guest = 935;
      sgx_prv = 936;
      plugdev = 911;
      node-exporter = 9100;
      # Ported NixOS service modules
      tor = 35;
      clamav = 51;
      wwwrun = 54;
      lighttpd = 77;
      bacula = 81;
      mysql = 84;
      firebird = 95;
      munin = 102;
      influxdb = 125;
      hbase = 158;
      opentsdb = 159;
      uwsgi = 201;
      mighttpd2 = 285;
      monetdb = 290;
      restic = 291;
      cfssl = 299;
      cassandra = 300;
      kapacitor = 308;
      cockroachdb = 313;
      hitch = 950;
      traefik = 951;
      etcd = 952;
      pgbouncer = 953;
      memcached = 954;
      neo4j = 955;
      openldap = 956;
      rethinkdb = 957;
      loki = 958;
      "_tuptime" = 959;
      vnstatd = 960;
      "zabbix-agent" = 961;
      mysqlbackup = 962;
      "oauth2-proxy" = 963;
      vaultwarden = 964;
      btrbk = 965;
      pgbackrest = 966;
      crowdsec = 967;
      munge = 968;
      reaction = 969;
      nagios = 970; # NixOS has no gid
      telegraf = 971; # NixOS has no gid
      acme = 978; # NixOS has no static gid
    };
  };
}
