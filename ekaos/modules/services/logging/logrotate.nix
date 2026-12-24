# logrotate: rotates, compresses and removes log files on a schedule.
#
# Ported from NixOS (nixos/modules/services/logging/logrotate.nix).
# Differences from NixOS:
#   - The long-removed `config`/`extraConfig`/`paths`/`configFile` options
#     (mkRemovedOptionModule shims) are not carried over.
#   - NixOS hardcodes `--mail=${pkgs.mailutils}/bin/mail` when any section
#     uses `mail`; mailutils is not packaged here, so the mail program is the
#     new `mailCommand` option (asserted to be set when `mail` is used).
#   - /etc/logrotate.conf is a regular copied file (mode 0644); EkaOS'
#     environment.etc has no per-file user/group, it is always root-owned.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.logrotate;

  # Inlined from NixOS's escapeSystemdExecArgs.
  escapeSystemdExecArg =
    arg:
    let
      s =
        if lib.isPath arg then
          "${arg}"
        else if lib.isString arg then
          arg
        else if lib.isInt arg || lib.isFloat arg || lib.isDerivation arg then
          toString arg
        else
          throw "escapeSystemdExecArg only allows strings, paths, numbers and derivations";
    in
    lib.replaceStrings [ "%" "$" ] [ "%%" "$$" ] (builtins.toJSON s);
  escapeSystemdExecArgs = lib.concatMapStringsSep " " escapeSystemdExecArg;

  generateLine =
    n: v:
    if
      builtins.elem n [
        "files"
        "priority"
        "enable"
        "global"
      ]
      || v == null
    then
      null
    else if builtins.elem n [ "frequency" ] then
      "${v}\n"
    else if
      builtins.elem n [
        "firstaction"
        "lastaction"
        "prerotate"
        "postrotate"
        "preremove"
      ]
    then
      "${n}\n    ${v}\n  endscript\n"
    else if lib.isInt v then
      "${n} ${toString v}\n"
    else if v == true then
      "${n}\n"
    else if v == false then
      "no${n}\n"
    else
      "${n} ${v}\n";
  generateSection =
    indent: settings:
    lib.concatStringsSep (lib.fixedWidthString indent " " "") (
      lib.filter (x: x != null) (lib.mapAttrsToList generateLine settings)
    );

  # generateSection includes a final newline hence weird closing brace
  mkConf =
    settings:
    if settings.global or false then
      generateSection 0 settings
    else
      ''
        ${lib.concatMapStringsSep "\n" (files: ''"${files}"'') (lib.toList settings.files)} {
          ${generateSection 2 settings}}
      '';

  settings = lib.sortProperties (
    lib.attrValues (
      lib.filterAttrs (_: settings: settings.enable) (
        lib.foldAttrs lib.recursiveUpdate { } [
          {
            header = {
              enable = true;
              missingok = true;
              notifempty = true;
              frequency = "weekly";
              rotate = 4;
            };
          }
          cfg.settings
          {
            header = {
              global = true;
              priority = 100;
            };
          }
        ]
      )
    )
  );
  configFile = pkgs.writeTextFile {
    name = "logrotate.conf";
    text = lib.concatStringsSep "\n" (map mkConf settings);
    checkPhase = lib.optionalString cfg.checkConfig ''
      # logrotate --debug also checks that users specified in config
      # file exist, but we only have sandboxed users here so brown these
      # out. according to man page that means su, create and createolddir.
      # files required to exist also won't be present, so missingok is forced.
      user=$(${pkgs.buildPackages.coreutils}/bin/id -un)
      group=$(${pkgs.buildPackages.coreutils}/bin/id -gn)
      sed -E -e "s/\bsu\s.*/su $user $group/" \
             -e "s/\b((create|createolddir)\b(\s+[0-9]+)?).*/\1 $user $group/" \
             -e "1imissingok" -e "s/\bnomissingok\b//" \
          $out > logrotate.conf
      # Since this makes for very verbose builds only show real error.
      # There is no way to control log level, but logrotate hardcodes
      # 'error:' at common log level, so we can use grep, taking care
      # to keep error codes
      set -o pipefail
      if ! ${pkgs.buildPackages.logrotate}/sbin/logrotate -s logrotate.status \
                      --debug logrotate.conf 2>&1 \
                  | ( ! grep "error:" ) > logrotate-error; then
              echo "Logrotate configuration check failed."
              echo "The failing configuration (after adjustments to pass tests in sandbox) was:"
              printf "%s\n" "-------"
              cat logrotate.conf
              printf "%s\n" "-------"
              echo "The error reported by logrotate was as follow:"
              printf "%s\n" "-------"
              cat logrotate-error
              printf "%s\n" "-------"
              echo "You can disable this check with services.logrotate.checkConfig = false,"
              echo "but if you think it should work please report this failure along with"
              echo "the config file being tested!"
              false
      fi
    '';
  };

  mailUsed = lib.foldr (n: a: a || (n.mail or false) != false) false (lib.attrValues cfg.settings);
  mailOption = lib.optionalString (
    mailUsed && cfg.mailCommand != null
  ) "--mail=${escapeSystemdExecArg cfg.mailCommand}";
in
{
  options = {
    services.logrotate = {
      enable = lib.mkEnableOption "the logrotate systemd service" // {
        default = lib.foldr (n: a: a || n.enable) false (lib.attrValues cfg.settings);
        defaultText = lib.literalExpression "cfg.settings != {}";
      };

      allowNetworking = lib.mkEnableOption "network access for logrotate";

      settings = lib.mkOption {
        default = { };
        description = ''
          logrotate freeform settings: each attribute here will define its own section,
          ordered by {option}`services.logrotate.settings.<name>.priority`,
          which can either define files to rotate with their settings
          or settings common to all further files settings.
          All attribute names not explicitly defined as sub-options here are passed through
          as logrotate config directives,
          refer to <https://linux.die.net/man/8/logrotate> for details.
        '';
        example = lib.literalExpression ''
          {
            # global options
            header = {
              dateext = true;
            };
            # example custom files
            "/var/log/mylog.log" = {
              frequency = "daily";
              rotate = 3;
            };
            "multiple paths" = {
               files = [
                "/var/log/first*.log"
                "/var/log/second.log"
              ];
            };
            # specify custom order of sections
            "/var/log/myservice/*.log" = {
              # ensure lower priority
              priority = 110;
              postrotate = '''
                systemctl reload myservice
              ''';
            };
          };
        '';
        type = lib.types.attrsOf (
          lib.types.submodule (
            { name, ... }:
            {
              freeformType =
                with lib.types;
                attrsOf (
                  nullOr (oneOf [
                    int
                    bool
                    str
                  ])
                );

              options = {
                enable = lib.mkEnableOption "setting individual kill switch" // {
                  default = true;
                };

                global = lib.mkOption {
                  type = lib.types.bool;
                  default = false;
                  description = ''
                    Whether this setting is a global option or not: set to have these
                    settings apply to all files settings with a higher priority.
                  '';
                };
                files = lib.mkOption {
                  type = with lib.types; either str (listOf str);
                  default = name;
                  defaultText = ''
                    The attrset name if not specified
                  '';
                  description = ''
                    Single or list of files for which rules are defined.
                    The files are quoted with double-quotes in logrotate configuration,
                    so globs and spaces are supported.
                    Note this setting is ignored if globals is true.
                  '';
                };

                frequency = lib.mkOption {
                  type = lib.types.nullOr lib.types.str;
                  default = null;
                  description = ''
                    How often to rotate the logs. Defaults to previously set global setting,
                    which itself defaults to weekly.
                  '';
                };

                priority = lib.mkOption {
                  type = lib.types.int;
                  default = 1000;
                  description = ''
                    Order of this logrotate block in relation to the others. The semantics are
                    the same as with `lib.mkOrder`. Smaller values are inserted first.
                  '';
                };
              };

            }
          )
        );
      };

      checkConfig = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Whether the config should be checked at build time.

          Some options are not checkable at build time because of the build sandbox:
          for example, the test does not know about existing files and system users are
          not known.
          These limitations mean we must adjust the file for tests (missingok is forced
          and users are replaced by dummy users), so tests are complemented by a
          logrotate-checkconf service that is enabled by default.
          This extra check can be disabled by disabling it at the systemd level with the
          {option}`systemd.services.logrotate-checkconf.enable` option.

          Conversely there are still things that might make this check fail incorrectly
          (e.g. a file path where we don't have access to intermediate directories):
          in this case you can disable the failing check with this option.
        '';
      };

      mailCommand = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = lib.literalExpression ''"''${pkgs.mailutils}/bin/mail"'';
        description = ''
          Command logrotate uses to mail rotated logs (passed as `--mail`). It
          is invoked like `mail -s <subject> <address>`, with the log on stdin.
          Must be set when any section uses the `mail` directive.
        '';
      };

      extraArgs = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Additional command line arguments to pass on logrotate invocation";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = mailUsed -> cfg.mailCommand != null;
        message = ''
          services.logrotate.settings uses the `mail` directive, but
          services.logrotate.mailCommand is not set (EkaOS has no mailutils
          package to default to).
        '';
      }
    ];

    # logrotate config has an include directive. As such, always generate the built-in config
    # in case it is useful to the user.
    # Users could choose to disable it with environment.etc."logrotate.conf".enable = false;
    environment.etc."logrotate.conf" = {
      source = configFile;
      # logrotate mandates that its config is always owned by root.
      # Copy into /etc to avoid user namespacing issues.
      mode = "0644";
    };

    systemd.services.logrotate = {
      description = "Logrotate Service";
      documentation = [
        "man:logrotate(8)"
        "man:logrotate(5)"
      ];
      startAt = "hourly";

      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${lib.getExe pkgs.logrotate} ${escapeSystemdExecArgs cfg.extraArgs} ${mailOption} /etc/logrotate.conf";

        # performance
        Nice = 19;
        IOSchedulingClass = "best-effort";
        IOSchedulingPriority = 7;

        # hardening
        CapabilityBoundingSet = [
          "CAP_CHOWN"
          "CAP_DAC_OVERRIDE"
          "CAP_FOWNER"
          "CAP_KILL"
          "CAP_SETUID"
          "CAP_SETGID"
        ];
        DevicePolicy = "closed";
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
        PrivateTmp = true;
        ProcSubset = "pid";
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        ProtectSystem = "full";
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = false; # can create sgid directories
        SystemCallArchitectures = "native";
        SystemCallFilter = [
          "@system-service"
          "~@privileged @resources"
          "@chown @setuid"
        ];
        UMask = "0027";
      }
      // lib.optionalAttrs (!cfg.allowNetworking) {
        PrivateNetwork = true; # e.g. mail delivery
        RestrictAddressFamilies = [ "AF_UNIX" ];
      };
    };
    systemd.services.logrotate-checkconf = {
      description = "Logrotate configuration check";
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${pkgs.logrotate}/sbin/logrotate ${escapeSystemdExecArgs cfg.extraArgs} --debug /etc/logrotate.conf";
      };
    };
  };
}
