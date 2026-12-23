# step-ca — smallstep certificate authority server
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.step-ca;
  settingsFormat = (pkgs.formats.json { });
in
{
  options = {
    services.step-ca = {
      enable = lib.mkEnableOption "the smallstep certificate authority server";
      openFirewall = lib.mkEnableOption "opening the certificate authority server port";
      package = lib.mkPackageOption pkgs "step-ca" { };
      address = lib.mkOption {
        type = lib.types.str;
        example = "127.0.0.1";
        description = ''
          The address (without port) the certificate authority should listen at.
          This combined with {option}`services.step-ca.port` overrides {option}`services.step-ca.settings.address`.
        '';
      };
      port = lib.mkOption {
        type = lib.types.port;
        example = 8443;
        description = ''
          The port the certificate authority should listen on.
          This combined with {option}`services.step-ca.address` overrides {option}`services.step-ca.settings.address`.
        '';
      };
      settings = lib.mkOption {
        type = with lib.types; attrsOf anything;
        description = ''
          Settings that go into {file}`ca.json`. See
          [the step-ca manual](https://smallstep.com/docs/step-ca/configuration)
          for more information. The easiest way to
          configure this module would be to run `step ca init`
          to generate {file}`ca.json` and then import it using
          `builtins.fromJSON`.
          [This article](https://smallstep.com/docs/step-cli/basic-crypto-operations#run-an-offline-x509-certificate-authority)
          may also be useful if you want to customize certain aspects of
          certificate generation for your CA.
          You need to change the database storage path to {file}`/var/lib/step-ca/db`.

          ::: {.warning}
          The {option}`services.step-ca.settings.address` option
          will be ignored and overwritten by
          {option}`services.step-ca.address` and
          {option}`services.step-ca.port`.
          :::
        '';
      };
      extraArgs = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        example = [
          "--resolver=10.1.2.3:53"
          "--quiet"
        ];
        description = "Ad-hoc command-line arguments passed to the service at startup.";
      };
      intermediatePasswordFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        example = "/run/keys/smallstep-password";
        description = ''
          Path to the file containing the password for the intermediate
          certificate private key.

          ::: {.warning}
          Make sure to use a quoted absolute path instead of a path literal
          to prevent it from being copied to the globally readable Nix
          store.
          :::
        '';
      };
    };
  };

  config = lib.mkIf config.services.step-ca.enable (
    let
      configFile = settingsFormat.generate "ca.json" (
        cfg.settings
        // {
          address = cfg.address + ":" + toString cfg.port;
        }
      );
    in
    {
      # configuration file indirection is needed to support reloading
      environment.etc."smallstep/ca.json".source = configFile;

      # EkaOS generated units replace packaged units entirely (NixOS layers a
      # drop-in over the upstream unit), so the upstream unit is reproduced
      # here with the NixOS overrides applied.
      systemd.services."step-ca" = {
        description = "step-ca service";
        documentation = [
          "https://smallstep.com/docs/step-ca"
          "https://smallstep.com/docs/step-ca/certificate-authority-server-production"
        ];
        wantedBy = [ "multi-user.target" ];
        after = [ "network-online.target" ];
        wants = [ "network-online.target" ];
        startLimitIntervalSec = 30;
        startLimitBurst = 3;
        restartTriggers = [ configFile ];
        serviceConfig = {
          Type = "notify";
          User = "step-ca";
          Group = "step-ca";
          UMask = "0077";
          Environment = "HOME=%S/step-ca";

          # LocalCredential handles file permission problems arising from the use of DynamicUser.
          LoadCredential = lib.mkIf (
            cfg.intermediatePasswordFile != null
          ) "intermediate_password:${cfg.intermediatePasswordFile}";

          ExecStart =
            "${cfg.package}/bin/step-ca /etc/smallstep/ca.json"
            + lib.optionalString (
              cfg.intermediatePasswordFile != null
            ) " --password-file \${CREDENTIALS_DIRECTORY}/intermediate_password"
            + lib.optionalString (cfg.extraArgs != [ ]) " ${lib.escapeShellArgs cfg.extraArgs}";
          ExecReload = "${pkgs.coreutils}/bin/kill --signal HUP $MAINPID";
          Restart = "on-failure";
          RestartSec = 5;
          TimeoutStopSec = 30;

          # Process capabilities & privileges
          AmbientCapabilities = "CAP_NET_BIND_SERVICE";
          CapabilityBoundingSet = "CAP_NET_BIND_SERVICE";
          SecureBits = "keep-caps";
          NoNewPrivileges = true;

          # Sandboxing (from the upstream unit)
          ProtectSystem = "full";
          ProtectHome = true;
          RestrictNamespaces = true;
          RestrictAddressFamilies = "AF_UNIX AF_INET AF_INET6";
          PrivateTmp = true;
          ProtectClock = true;
          ProtectControlGroups = true;
          ProtectKernelTunables = true;
          ProtectKernelLogs = true;
          ProtectKernelModules = true;
          LockPersonality = true;
          RestrictSUIDSGID = true;
          RemoveIPC = true;
          RestrictRealtime = true;
          PrivateDevices = true;
          SystemCallFilter = "@system-service";
          SystemCallArchitectures = "native";
          MemoryDenyWriteExecute = true;

          # ProtectProc = "invisible"; # not supported by upstream yet
          # ProcSubset = "pid"; # not supported by upstream yet
          # PrivateUsers = true; # doesn't work with privileged ports therefore not supported by upstream

          # NixOS also declares a static step-ca user; EkaOS relies on
          # DynamicUser alone so no static id is needed.
          DynamicUser = true;
          StateDirectory = "step-ca";
        };
      };

      networking.firewall = lib.mkIf cfg.openFirewall {
        allowedTCPPorts = [ cfg.port ];
      };
    }
  );
}
