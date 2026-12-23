{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.services.zrepl;
  # YAML is a superset of JSON; pkgs.formats.yaml needs remarshal, which
  # ekapkgs does not provide yet.
  format = pkgs.formats.json { };
  configFile = format.generate "zrepl.yml" cfg.settings;
in
{

  options = {
    services.zrepl = {
      enable = lib.mkEnableOption "zrepl";

      package = lib.mkPackageOption pkgs "zrepl" { };

      settings = lib.mkOption {
        default = { };
        description = ''
          Configuration for zrepl. See <https://zrepl.github.io/configuration.html>
          for more information.
        '';
        type = lib.types.submodule {
          freeformType = format.type;
        };
      };
    };
  };

  ### Implementation ###

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    # zrepl looks for its config in this location by default. This
    # allows the use of e.g. `zrepl signal wakeup <job>` without having
    # to specify the storepath of the config.
    environment.etc."zrepl/zrepl.yml".source = configFile;

    # EkaOS generates complete units, so it cannot layer the settings below
    # on top of the unit pkgs.zrepl ships; that unit is reproduced here.
    systemd.services.zrepl = {
      description = "zrepl daemon";
      documentation = [ "https://zrepl.github.io" ];
      wantedBy = [ "zfs.target" ];
      after = [ "zfs.target" ];

      path = [ config.boot.zfs.package ];
      restartTriggers = [ configFile ];

      # Make Go produce coredumps
      environment.GOTRACEBACK = "crash";

      serviceConfig = {
        Type = "simple";
        ExecStartPre = "${lib.getExe cfg.package} --config /etc/zrepl/zrepl.yml configcheck";
        ExecStart = "${lib.getExe cfg.package} --config /etc/zrepl/zrepl.yml daemon";
        RuntimeDirectory = [
          "zrepl"
          "zrepl/stdinserver"
        ];
        RuntimeDirectoryMode = "0700";
        Restart = "on-failure";
      };
    };
  };
}
