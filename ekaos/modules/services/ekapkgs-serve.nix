# ekapkgs-serve binary cache server
#
# Ported from ekapkgs-cli's NixOS module (nix/module.nix). Differences:
# - the user and group get static ids (ids.uids.ekapkgs), as ekaos needs
# - serviceConfig values are strings, so list-valued keys are joined
# - the key generator checks for an existing key in its script, since
#   ekaos services have no unitConfig for ConditionPathExists
# - no socketActivation option: ekaos has no system socket units yet
# - an `ekapkgs-serve-admin` wrapper runs the token subcommands against
#   the service's state directory
#
# Push tokens: `ekapkgs-serve-admin token create <name>` writes to the
# token store, which the server reads at startup (restart it afterwards).
# Alternatively set EKAPKGS_ADMIN_TOKEN through environmentFile and mint
# tokens at runtime with `POST /api/v1/tokens` and that admin token.
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.ekapkgs-serve;
  settingsFormat = pkgs.formats.toml { };

  stateDir = "/var/lib/${cfg.stateDirectory}";
  storagePath = cfg.settings.storage.path or null;
  bind = cfg.settings.server.bind;

  credentialPath = "/run/credentials/ekapkgs-serve.service/signing-key";

  generatedKeyDir = "/var/lib/${cfg.stateDirectory}-keys";
  generatedKeyFile = "${generatedKeyDir}/secret.key";
  signingKeyFile = if cfg.signingKeyFile != null then cfg.signingKeyFile else generatedKeyFile;

  # Token subcommands find the token store through STATE_DIRECTORY
  adminWrapper = pkgs.writeShellScriptBin "ekapkgs-serve-admin" ''
    if [ "$(id -u)" != 0 ]; then
      echo "ekapkgs-serve-admin: run as root" >&2
      exit 1
    fi
    export STATE_DIRECTORY=${stateDir}
    exec ${pkgs.util-linux}/bin/setpriv \
      --reuid=${cfg.user} --regid=${cfg.group} --init-groups \
      ${cfg.package}/bin/ekapkgs-serve --config ${cfg.configFile} "$@"
  '';
in
{
  options.services.ekapkgs-serve = {
    enable = mkEnableOption "the ekapkgs binary cache server";

    package = mkOption {
      type = types.package;
      default = pkgs.ekapkgs-serve;
      defaultText = literalExpression "pkgs.ekapkgs-serve";
      description = "The ekapkgs-serve package to run.";
    };

    user = mkOption {
      type = types.str;
      default = "ekapkgs";
      description = "System user the server runs as.";
    };

    group = mkOption {
      type = types.str;
      default = "ekapkgs";
      description = "Group the server runs as.";
    };

    stateDirectory = mkOption {
      type = types.str;
      default = "ekapkgs-serve";
      description = "Subdirectory under /var/lib for the server's state and token store.";
    };

    signingKeyFile = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "/run/secrets/cache-signing-key";
      description = ''
        Path to the nix signing secret key, read at runtime (it is not
        copied to the store). When null, a key named
        `''${config.networking.hostName}-ekapkgs-1` is generated on first
        start under /var/lib/''${stateDirectory}-keys.
      '';
    };

    environmentFile = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "/run/secrets/ekapkgs-serve.env";
      description = ''
        File with further environment variables, read at runtime, e.g.
        EKAPKGS_ADMIN_TOKEN to enable token minting over the API, or S3
        credentials.
      '';
    };

    settings = mkOption {
      type = types.submodule {
        freeformType = settingsFormat.type;
        options.server.bind = mkOption {
          type = types.str;
          default = "127.0.0.1:8080";
          description = "Address to listen on (host:port, or unix:/path).";
        };
      };
      default = { };
      description = ''
        Configuration for ekapkgs-serve, serialised to TOML and passed
        with --config. See crates/ekapkgs-serve/src/config.rs upstream.
      '';
    };

    configFile = mkOption {
      type = types.path;
      readOnly = true;
      default = settingsFormat.generate "ekapkgs-serve.toml" cfg.settings;
      defaultText = literalExpression "TOML generated from settings";
      description = "The generated configuration file.";
    };

    openFirewall = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to open the firewall for the server port.";
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = !(cfg.openFirewall && hasPrefix "unix:" bind);
        message = "services.ekapkgs-serve.openFirewall needs a TCP settings.server.bind.";
      }
    ];

    # Required by the config schema; the --signing-key flag (populated via
    # LoadCredential) is what the server actually reads.
    services.ekapkgs-serve.settings.signing.secret_key_file = mkDefault credentialPath;

    environment.systemPackages = [
      cfg.package
      adminWrapper
    ];

    users.users = mkIf (cfg.user == "ekapkgs") {
      ekapkgs = {
        isSystemUser = true;
        uid = mkDefault config.ids.uids.ekapkgs;
        group = cfg.group;
        homeDirectory = stateDir;
        createHome = false;
        description = "ekapkgs binary cache server";
      };
    };

    users.groups = mkIf (cfg.group == "ekapkgs") {
      ekapkgs.gid = mkDefault config.ids.gids.ekapkgs;
    };

    # ReadWritePaths entries must exist before the mount namespace is set up,
    # which happens before systemd would let the service create them.
    tmpfiles.rules = optional (storagePath != null) {
      type = "directory";
      path = storagePath;
      mode = "0750";
      inherit (cfg) user group;
    };

    systemd.services.ekapkgs-serve-keygen = mkIf (cfg.signingKeyFile == null) {
      description = "Generate ekapkgs-serve signing key";
      wantedBy = [ "ekapkgs-serve.service" ];
      before = [ "ekapkgs-serve.service" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      script = ''
        if [ -e ${generatedKeyFile} ]; then
          exit 0
        fi
        install -d -m 0700 ${generatedKeyDir}
        umask 0077
        ${config.nix.package}/bin/nix --extra-experimental-features nix-command \
          key generate-secret --key-name ${config.networking.hostName}-ekapkgs-1 \
          > ${generatedKeyFile}.tmp
        mv ${generatedKeyFile}.tmp ${generatedKeyFile}
      '';
    };

    systemd.services.ekapkgs-serve = {
      description = "ekapkgs binary cache server";
      wantedBy = [ "multi-user.target" ];
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];

      serviceConfig = {
        Type = "notify";
        WatchdogSec = 15;
        LoadCredential = "signing-key:${signingKeyFile}";
        ExecStart = escapeShellArgs [
          "${cfg.package}/bin/ekapkgs-serve"
          "--config"
          cfg.configFile
          "--signing-key"
          credentialPath
        ];
        Restart = "on-failure";
        RestartSec = "10s";

        User = cfg.user;
        Group = cfg.group;

        StateDirectory = cfg.stateDirectory;
        StateDirectoryMode = "0750";
        RuntimeDirectory = "ekapkgs-serve";
        RuntimeDirectoryMode = "0700";
        WorkingDirectory = stateDir;

        NoNewPrivileges = true;
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        PrivateDevices = true;
        ProtectKernelTunables = true;
        ProtectKernelModules = true;
        ProtectKernelLogs = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        RestrictSUIDSGID = true;
        RestrictAddressFamilies = "AF_UNIX AF_INET AF_INET6";
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        # One key only: the upstream module's extra "~@privileged ~@resources"
        # deny lines need repeated keys, and CapabilityBoundingSet= already
        # makes the privileged calls fail.
        SystemCallFilter = "@system-service";
        CapabilityBoundingSet = "";
        LimitNOFILE = 65536;
        ProcSubset = "pid";
        ProtectProc = "invisible";
        SystemCallArchitectures = "native";
        RestrictNamespaces = true;
        RestrictRealtime = true;
        DevicePolicy = "closed";
        UMask = "0077";

        ReadWritePaths = concatStringsSep " " (
          [
            "/nix/var/nix/daemon-socket"
            stateDir
          ]
          ++ optional (storagePath != null) storagePath
        );
      }
      // optionalAttrs (cfg.environmentFile != null) {
        EnvironmentFile = cfg.environmentFile;
      };
    };

    networking.firewall.allowedTCPPorts = mkIf cfg.openFirewall [
      (toInt (last (splitString ":" bind)))
    ];
  };
}
