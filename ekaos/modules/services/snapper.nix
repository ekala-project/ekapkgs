# snapper — filesystem snapshot management
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.snapper;

  mkValue =
    v:
    if isList v then
      "\"${
        concatMapStringsSep " " (escape [
          "\\"
          " "
        ]) v
      }\""
    else if v == true then
      "yes"
    else if v == false then
      "no"
    else if isString v then
      "\"${v}\""
    else
      builtins.toJSON v;

  mkKeyValue = k: v: "${k}=${mkValue v}";

  # "it's recommended to always specify the filesystem type" -- snapper-configs(5)
  defaultOf = k: if k == "FSTYPE" then null else configOptions.${k}.default or null;

  safeStr = types.strMatching "[^\n\"]*" // {
    description = "string without line breaks or quotes";
    descriptionClass = "conjunction";
  };

  intOrNumberOrRange = types.either types.ints.unsigned (
    types.strMatching "[[:digit:]]+(-[[:digit:]]+)?"
    // {
      description = "string containing either a number or a range";
      descriptionClass = "conjunction";
    }
  );

  timelineLimit =
    default:
    mkOption {
      type = intOrNumberOrRange;
      inherit default;
      description = "Limits for timeline cleanup.";
    };

  configOptions = {
    SUBVOLUME = mkOption {
      type = types.path;
      description = ''
        Path of the subvolume or mount point. It must contain a subvolume
        named `.snapshots`. See the PERMISSIONS section of {manpage}`snapper(8)`.
      '';
    };

    FSTYPE = mkOption {
      type = types.enum [
        "btrfs"
        "bcachefs"
      ];
      default = "btrfs";
      description = "Filesystem type. Only btrfs is stable; bcachefs support is experimental.";
    };

    ALLOW_GROUPS = mkOption {
      type = types.listOf safeStr;
      default = [ ];
      description = "Groups allowed to operate on the config.";
    };

    ALLOW_USERS = mkOption {
      type = types.listOf safeStr;
      default = [ ];
      example = [ "alice" ];
      description = ''Users allowed to operate on the config. "root" is always allowed.'';
    };

    TIMELINE_CLEANUP = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to run the timeline cleanup algorithm for the config.";
    };

    TIMELINE_CREATE = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to create timeline (hourly) snapshots.";
    };

    TIMELINE_LIMIT_HOURLY = timelineLimit 10;
    TIMELINE_LIMIT_DAILY = timelineLimit 10;
    TIMELINE_LIMIT_WEEKLY = timelineLimit 0;
    TIMELINE_LIMIT_MONTHLY = timelineLimit 10;
    TIMELINE_LIMIT_QUARTERLY = timelineLimit 0;
    TIMELINE_LIMIT_YEARLY = timelineLimit 10;
  };

  # Convert a systemd.time(7) span such as "1d", "12h", "30min" or "3600" to
  # seconds, for the cross-platform timer interval.
  spanUnits = {
    "" = 1;
    s = 1;
    sec = 1;
    second = 1;
    seconds = 1;
    m = 60;
    min = 60;
    minute = 60;
    minutes = 60;
    h = 3600;
    hr = 3600;
    hour = 3600;
    hours = 3600;
    d = 86400;
    day = 86400;
    days = 86400;
    w = 604800;
    week = 604800;
    weeks = 604800;
  };
  parsedCleanupInterval = builtins.match "([0-9]+) *([a-z]*)" cfg.cleanupInterval;
  cleanupIntervalValid =
    parsedCleanupInterval != null && spanUnits ? ${elemAt parsedCleanupInterval 1};
  cleanupIntervalSeconds =
    toInt (elemAt parsedCleanupInterval 0) * spanUnits.${elemAt parsedCleanupInterval 1};

  helper = "${cfg.package}/lib/snapper/systemd-helper";
in

{
  options.services.snapper = {
    enable = mkOption {
      type = types.bool;
      default = cfg.configs != { };
      defaultText = literalExpression "config.services.snapper.configs != { }";
      description = "Whether to enable snapper, a filesystem snapshot management tool.";
    };

    package = mkOption {
      type = types.package;
      default = pkgs.snapper;
      description = "snapper package to use.";
    };

    snapshotInterval = mkOption {
      type = types.str;
      default = "hourly";
      description = ''
        How often timeline snapshots are taken, as a calendar expression
        ({manpage}`systemd.time(7)`).
      '';
    };

    persistentTimer = mkOption {
      type = types.bool;
      default = false;
      example = true;
      description = ''
        Whether a timeline snapshot missed while the system was off is taken
        right away at the next boot (systemd `Persistent=`).
      '';
    };

    cleanupInterval = mkOption {
      type = types.str;
      default = "1d";
      example = "12h";
      description = ''
        Time between snapshot cleanup runs: a number with an optional unit
        (`s`, `min`, `h`, `d`, `w`, ...). The first run is 10 minutes after boot.
      '';
    };

    filters = mkOption {
      type = types.nullOr types.lines;
      default = null;
      description = "Global display difference filter. See {manpage}`snapper(8)`.";
    };

    configs = mkOption {
      default = { };
      example = literalExpression ''
        {
          home = {
            SUBVOLUME = "/home";
            ALLOW_USERS = [ "alice" ];
            TIMELINE_CREATE = true;
            TIMELINE_CLEANUP = true;
          };
        }
      '';
      description = ''
        Subvolume configurations, written to {file}`/etc/snapper/configs/<name>`.
        Any key from {manpage}`snapper-configs(5)` is accepted, even if it is
        not documented here.
      '';
      type = types.attrsOf (
        types.submodule {
          freeformType = types.attrsOf (
            types.oneOf [
              (types.listOf safeStr)
              types.bool
              safeStr
              types.number
            ]
          );
          options = configOptions;
        }
      );
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = cleanupIntervalValid;
        message = "services.snapper.cleanupInterval must be a number with an optional unit such as \"1d\" or \"12h\", got \"${cfg.cleanupInterval}\".";
      }
    ];

    environment.systemPackages = [ cfg.package ];

    # snapper hard-codes /etc/sysconfig/snapper and /etc/snapper/configs.
    environment.etc = {
      "sysconfig/snapper".text = ''
        SNAPPER_CONFIGS="${concatStringsSep " " (attrNames cfg.configs)}"
      '';
    }
    // mapAttrs' (
      name: subvolume:
      nameValuePair "snapper/configs/${name}" {
        text = generators.toKeyValue { inherit mkKeyValue; } (
          filterAttrs (k: v: v != defaultOf k) subvolume
        );
      }
    ) cfg.configs
    // optionalAttrs (cfg.filters != null) { "snapper/filters/default.txt".text = cfg.filters; };

    # snapperd is D-Bus activated from the package's service files.
    services.dbus.packages = [ cfg.package ];
    systemd.packages = [ cfg.package ];

    # These replace the package's snapper-timeline/snapper-cleanup units,
    # which are never enabled on their own.
    timers.snapper-timeline = {
      enable = true;
      description = "Timeline of Snapper Snapshots";
      script = "exec ${helper} --timeline";
      schedule = {
        calendar = cfg.snapshotInterval;
        persistent = cfg.persistentTimer;
      };
    };

    timers.snapper-cleanup = {
      enable = true;
      description = "Cleanup of Snapper Snapshots";
      script = "exec ${helper} --cleanup";
      schedule = {
        onBoot = "10min";
        interval = if cleanupIntervalValid then cleanupIntervalSeconds else 86400;
      };
    };
  };
}
