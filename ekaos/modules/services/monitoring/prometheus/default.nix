# Prometheus monitoring server
#
# A minimal take on NixOS's services.prometheus: the same option names for
# the parts that exist, with scrape configs and the like left freeform
# (RFC 42) instead of typed.
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.prometheus;
  mlib = import ../lib.nix { inherit lib pkgs; };
  inherit (mlib) yaml yesNo;

  workingDir = "/var/lib/" + cfg.stateDir;

  checkConfigEnabled =
    (isBool cfg.checkConfig && cfg.checkConfig) || cfg.checkConfig == "syntax-only";

  # Run promtool against a file at build time; the result links to the file
  promtoolCheck =
    what: name: file:
    if checkConfigEnabled then
      pkgs.runCommand "${name}-${replaceStrings [ " " ] [ "" ] what}-checked"
        {
          preferLocalBuild = true;
          nativeBuildInputs = [ cfg.package.cli ];
        }
        ''
          ln -s ${file} $out
          promtool ${what} $out
        ''
    else
      file;

  ruleFiles = map (promtoolCheck "check rules" "rules") (
    cfg.ruleFiles
    ++ optional (cfg.rules != [ ]) (pkgs.writeText "prometheus.rules" (concatStringsSep "\n" cfg.rules))
  );

  promConfig = filterAttrs (_: v: v != [ ] && v != { }) {
    global = cfg.globalConfig;
    scrape_configs = cfg.scrapeConfigs;
    rule_files = ruleFiles;
    alerting = optionalAttrs (cfg.alertmanagers != [ ]) { inherit (cfg) alertmanagers; };
    remote_write = cfg.remoteWrite;
    remote_read = cfg.remoteRead;
  };

  prometheusYml =
    let
      yml =
        if cfg.configText != null then
          pkgs.writeText "prometheus.yml" cfg.configText
        else
          yaml.generate "prometheus.yml" promConfig;
    in
    promtoolCheck "check config ${
      optionalString (cfg.checkConfig == "syntax-only") "--syntax-only"
    }" "prometheus.yml" yml;

  cmdlineArgs = [
    "--config.file=${prometheusYml}"
    "--web.listen-address=${cfg.listenAddress}:${toString cfg.port}"
    "--storage.tsdb.path=${workingDir}/data/"
  ]
  ++ optional (cfg.webExternalUrl != null) "--web.external-url=${cfg.webExternalUrl}"
  ++ optional (cfg.retentionTime != null) "--storage.tsdb.retention.time=${cfg.retentionTime}"
  ++ cfg.extraFlags;
in

{
  options.services.prometheus = {
    enable = mkEnableOption "the Prometheus monitoring server";

    package = mkOption {
      type = types.package;
      default = pkgs.prometheus;
      defaultText = literalExpression "pkgs.prometheus";
      description = "The Prometheus package to use. Its `cli` output provides promtool.";
    };

    port = mkOption {
      type = types.port;
      default = 9090;
      description = "Port to listen on.";
    };

    listenAddress = mkOption {
      type = types.str;
      default = "0.0.0.0";
      description = "Address to listen on for the web interface, API, and telemetry.";
    };

    stateDir = mkOption {
      type = types.str;
      default = "prometheus2";
      description = ''
        Directory below `/var/lib` to store Prometheus metrics data.
        It is created by systemd (`StateDirectory=`) and must be relative.
      '';
    };

    retentionTime = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "15d";
      description = "How long to retain samples in storage; null keeps Prometheus' default.";
    };

    webExternalUrl = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "https://example.com/prometheus";
      description = "The URL under which Prometheus is externally reachable.";
    };

    globalConfig = mkOption {
      type = yaml.type;
      default = { };
      example = {
        scrape_interval = "15s";
        evaluation_interval = "15s";
      };
      description = ''
        The `global` section of prometheus.yml. Freeform: keys are passed
        through as written; null values are dropped.
      '';
    };

    scrapeConfigs = mkOption {
      type = types.listOf yaml.type;
      default = [ ];
      example = literalExpression ''
        [
          {
            job_name = "node";
            static_configs = [ { targets = [ "localhost:9100" ]; } ];
          }
        ]
      '';
      description = ''
        The `scrape_configs` section of prometheus.yml, as a list of
        freeform scrape configurations (see the Prometheus documentation).
      '';
    };

    rules = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "Alerting and/or recording rules, as YAML documents, written to one rule file.";
    };

    ruleFiles = mkOption {
      type = types.listOf types.path;
      default = [ ];
      description = "Rule files to load, in addition to `rules`.";
    };

    alertmanagers = mkOption {
      type = types.listOf yaml.type;
      default = [ ];
      example = literalExpression ''
        [ { static_configs = [ { targets = [ "localhost:9093" ]; } ]; } ]
      '';
      description = "The `alerting.alertmanagers` section of prometheus.yml (freeform).";
    };

    remoteWrite = mkOption {
      type = types.listOf yaml.type;
      default = [ ];
      description = "The `remote_write` section of prometheus.yml (freeform).";
    };

    remoteRead = mkOption {
      type = types.listOf yaml.type;
      default = [ ];
      description = "The `remote_read` section of prometheus.yml (freeform).";
    };

    configText = mkOption {
      type = types.nullOr types.lines;
      default = null;
      description = ''
        Literal prometheus.yml, used instead of the file generated from the
        options above when set.
      '';
    };

    extraFlags = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "Extra command-line flags to pass to Prometheus.";
    };

    checkConfig = mkOption {
      type = with types; either bool (enum [ "syntax-only" ]);
      default = true;
      example = "syntax-only";
      description = ''
        Check the configuration (and rule files) with promtool at build time.
        `"syntax-only"` skips checks that read files the configuration
        refers to, such as password or certificate files that only exist
        on the running system.
      '';
    };

    openFirewall = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to open the Prometheus port in the firewall.";
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = !hasPrefix "/" cfg.stateDir;
        message = "services.prometheus.stateDir must be relative to /var/lib, not absolute.";
      }
    ];

    users.users.prometheus = {
      isSystemUser = true;
      uid = config.ids.uids.prometheus;
      group = "prometheus";
      description = "Prometheus daemon user";
      homeDirectory = workingDir;
    };
    users.groups.prometheus.gid = config.ids.gids.prometheus;

    environment.systemPackages = [ cfg.package.cli ];

    networking.firewall.allowedTCPPorts = mkIf cfg.openFirewall [ cfg.port ];

    systemd.services.prometheus = {
      description = "Prometheus monitoring server";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];
      serviceConfig = {
        ExecStart = "${cfg.package}/bin/prometheus ${escapeShellArgs cmdlineArgs}";
        ExecReload = "${pkgs.coreutils}/bin/kill -HUP $MAINPID";
        User = "prometheus";
        Group = "prometheus";
        Restart = "always";
        WorkingDirectory = workingDir;
        StateDirectory = cfg.stateDir;
        StateDirectoryMode = "0700";
        # Hardening
        CapabilityBoundingSet = "";
        LockPersonality = yesNo true;
        NoNewPrivileges = yesNo true;
        PrivateDevices = yesNo true;
        PrivateTmp = yesNo true;
        ProtectClock = yesNo true;
        ProtectControlGroups = yesNo true;
        ProtectHome = yesNo true;
        ProtectHostname = yesNo true;
        ProtectKernelLogs = yesNo true;
        ProtectKernelModules = yesNo true;
        ProtectKernelTunables = yesNo true;
        ProtectSystem = "strict";
        RestrictAddressFamilies = "AF_INET AF_INET6 AF_UNIX";
        RestrictNamespaces = yesNo true;
        RestrictRealtime = yesNo true;
        RestrictSUIDSGID = yesNo true;
        SystemCallArchitectures = "native";
        UMask = "0027";
      };
    };
  };
}
