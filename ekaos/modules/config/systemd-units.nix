# Systemd unit and session variable options
#
# Provides the systemd.* and environment.sessionVariables options
# consumed by desktop environment modules. The systemd service
# manager translates these into unit files under /etc/systemd/.
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  unitPath = import ../../lib/unit-path.nix {
    inherit lib pkgs;
    systemd = config.systemd.package;
  };

  cfg = config.systemd;

  switchKeys = import ../../lib/systemd-switch-keys.nix { inherit lib pkgs; };

  # Options read by the switch engine (see lib/systemd-switch-keys.nix).
  stopOnRemovalOption = mkOption {
    type = types.bool;
    default = true;
    description = "Whether to stop the unit when it is removed from the configuration on switch.";
  };

  onlyManualStartOption = mkOption {
    type = types.bool;
    default = false;
    description = "Whether the switch engine must never start or restart this unit itself.";
  };

  triggersOption =
    what:
    mkOption {
      type = types.listOf types.unspecified;
      default = [ ];
      description = ''
        Values that ${what} the unit on switch when they change, even if the
        unit file itself did not.
      '';
    };

  # Type for systemd unit configuration (serviceConfig, socketConfig, etc.)
  # As in NixOS, a list becomes one line per element (so `ExecStartPre` or
  # `ReadWritePaths` can be given several times, and `[ "" ... ]` resets an
  # inherited value) and null drops the key.
  unitConfigAtom = types.oneOf [
    types.str
    types.int
    types.bool
    types.path
    types.package
  ];
  unitConfigType = types.attrsOf (
    types.nullOr (types.either unitConfigAtom (types.listOf unitConfigAtom))
  );

  renderUnitValue =
    v:
    if v == true then
      "true"
    else if v == false then
      "false"
    else
      toString v;

  # Render a unit section attrset as `Key=value` lines
  renderSection =
    attrs:
    concatStringsSep "\n" (
      concatLists (
        mapAttrsToList (k: v: map (x: "${k}=${renderUnitValue x}") (toList v)) (
          filterAttrs (_: v: v != null) attrs
        )
      )
    );

  unitListOption =
    description:
    mkOption {
      type = types.listOf types.str;
      default = [ ];
      inherit description;
    };

  # [Unit] options shared by services, sockets and timers
  commonUnitOptions = {
    overrideStrategy = mkOption {
      type = types.enum [
        "asDropinIfExists"
        "asDropin"
      ];
      default = "asDropinIfExists";
      description = ''
        How the unit is installed. With `asDropinIfExists` it becomes the
        drop-in `<unit>.d/overrides.conf` when a package (or systemd itself)
        already ships a unit of that name, and a full unit otherwise.
        `asDropin` always writes a drop-in. As in NixOS, settings in a
        drop-in add to the packaged unit; reset list-valued keys such as
        ExecStart with `[ "" ... ]`.
      '';
    };

    partOf = unitListOption "Units whose stop or restart also stops or restarts this unit.";
    requisite = unitListOption "Units that must already be active for this unit to start.";
    upholds = unitListOption "Units that are kept running while this unit is active.";
    onFailure = unitListOption "Units activated when this unit enters the failed state.";
    onSuccess = unitListOption "Units activated when this unit stops successfully.";
    documentation = unitListOption "Documentation URIs for this unit.";

    unitConfig = mkOption {
      type = unitConfigType;
      default = { };
      description = "Additional systemd [Unit] section options.";
    };
  };

  commonUnitLines =
    u:
    concatStringsSep "\n" (
      optional ((u.documentation or [ ]) != [ ]) "Documentation=${concatStringsSep " " u.documentation}"
      ++ map (d: "PartOf=${d}") (u.partOf or [ ])
      ++ map (d: "Requisite=${d}") (u.requisite or [ ])
      ++ map (d: "Upholds=${d}") (u.upholds or [ ])
      ++ map (d: "OnFailure=${d}") (u.onFailure or [ ])
      ++ map (d: "OnSuccess=${d}") (u.onSuccess or [ ])
      ++ optional ((u.unitConfig or { }) != { }) (renderSection u.unitConfig)
    );

  # Type for a systemd service unit
  serviceOptions = {
    options = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Whether to enable this service.";
      };

      description = mkOption {
        type = types.str;
        default = "";
        description = "Service description.";
      };

      after = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Units that must start before this service.";
      };

      before = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Units that must start after this service.";
      };

      wants = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Units wanted by this service.";
      };

      requires = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Units required by this service.";
      };

      bindsTo = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Units this service binds to.";
      };

      conflicts = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Units that conflict with this service.";
      };

      wantedBy = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Targets that want this service.";
      };

      requiredBy = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Targets that require this service.";
      };

      restartIfChanged = mkOption {
        type = types.bool;
        default = true;
        description = ''
          Whether to restart the service on switch when its unit changed.
          When false the service keeps running the old configuration until
          it is restarted by other means.
        '';
      };

      reloadIfChanged = mkOption {
        type = types.bool;
        default = false;
        description = ''
          Whether to reload instead of restart the service on switch when its
          unit changed. Takes precedence over restartIfChanged.
        '';
      };

      stopIfChanged = mkOption {
        type = types.bool;
        default = true;
        description = ''
          Whether a changed service is stopped before activation and started
          afterwards. When false it is restarted after activation instead,
          which keeps it running across the activation script (useful for
          services such as sshd).
        '';
      };

      notSocketActivated = mkOption {
        type = types.bool;
        default = false;
        description = ''
          Whether the switch engine must restart this service directly even if
          a socket of the same name exists, instead of restarting the socket.
        '';
      };

      restartTriggers = triggersOption "restart";
      reloadTriggers = triggersOption "reload";
      stopOnRemoval = stopOnRemovalOption;
      onlyManualStart = onlyManualStartOption;

      environment = mkOption {
        type = types.attrsOf (
          types.nullOr (
            types.oneOf [
              types.str
              types.path
              types.package
            ]
          )
        );
        default = { };
        description = "Environment variables for this service (null entries are dropped).";
      };

      path = mkOption {
        type = types.listOf (types.either types.package types.str);
        default = [ ];
        description = ''
          Packages (or plain directories) whose `bin` and `sbin`
          subdirectories are added to the service PATH.
        '';
      };

      script = mkOption {
        type = types.nullOr types.lines;
        default = null;
        description = "Shell script to run as ExecStart.";
      };

      scriptArgs = mkOption {
        type = types.str;
        default = "";
        description = "Arguments passed to the `script` (systemd specifiers such as `%i` are expanded).";
      };

      preStart = mkOption {
        type = types.lines;
        default = "";
        description = "Shell commands run before the main process (ExecStartPre).";
      };

      postStart = mkOption {
        type = types.lines;
        default = "";
        description = "Shell commands run after the main process started (ExecStartPost).";
      };

      reload = mkOption {
        type = types.lines;
        default = "";
        description = "Shell commands run on reload (ExecReload).";
      };

      preStop = mkOption {
        type = types.lines;
        default = "";
        description = "Shell commands run to stop the service (ExecStop).";
      };

      postStop = mkOption {
        type = types.lines;
        default = "";
        description = "Shell commands run after the service stopped (ExecStopPost).";
      };

      startAt = mkOption {
        type = types.either types.str (types.listOf types.str);
        default = [ ];
        example = "Sun 14:00:00";
        description = ''
          When to start the service, in systemd.time(7) calendar syntax. A
          non-empty value generates a timer of the same name.
        '';
      };

      startLimitBurst = mkOption {
        type = types.nullOr types.int;
        default = null;
        description = "StartLimitBurst= of the [Unit] section.";
      };

      startLimitIntervalSec = mkOption {
        type = types.nullOr types.int;
        default = null;
        description = "StartLimitIntervalSec= of the [Unit] section.";
      };

      serviceConfig = mkOption {
        type = unitConfigType;
        default = { };
        description = "Systemd [Service] section options.";
      };

      enableStrictShellChecks = mkOption {
        type = types.bool;
        default = cfg.enableStrictShellChecks;
        defaultText = literalExpression "config.systemd.enableStrictShellChecks";
        description = ''
          Whether to run shellcheck on this service's script, preStart,
          postStart, reload, preStop and postStop, and run them with
          errexit, nounset and pipefail (writeShellApplication).
        '';
      };
    }
    // commonUnitOptions;
  };

  # Type for a systemd socket unit
  socketOptions = {
    options = {
      description = mkOption {
        type = types.str;
        default = "";
        description = "Socket description.";
      };

      wantedBy = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Targets that want this socket.";
      };

      stopOnRemoval = stopOnRemovalOption;
      onlyManualStart = onlyManualStartOption;

      requiredBy = unitListOption "Targets that require this socket.";
      after = unitListOption "Units that must start before this socket.";
      before = unitListOption "Units that must start after this socket.";
      wants = unitListOption "Units wanted by this socket.";
      requires = unitListOption "Units required by this socket.";
      bindsTo = unitListOption "Units this socket binds to.";
      conflicts = unitListOption "Units that conflict with this socket.";

      listenStreams = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Stream socket addresses to listen on.";
      };

      listenDatagrams = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Datagram socket addresses to listen on.";
      };

      socketConfig = mkOption {
        type = unitConfigType;
        default = { };
        description = "Systemd [Socket] section options.";
      };
    }
    // commonUnitOptions;
  };

  # Type for a systemd target unit
  targetOptions = {
    options = {
      description = mkOption {
        type = types.str;
        default = "";
        description = "Target description.";
      };

      wants = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Units wanted by this target.";
      };

      requires = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Units required by this target.";
      };

      after = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Units that must start before this target.";
      };

      before = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Units that must start after this target.";
      };

      bindsTo = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Units this target is bound to; it stops when they stop.";
      };

      partOf = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Units whose stop or restart also stops or restarts this target.";
      };

      conflicts = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Units that cannot run at the same time as this target.";
      };

      documentation = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Documentation URIs for this target.";
      };

      wantedBy = unitListOption "Units that want this target.";
      requiredBy = unitListOption "Units that require this target.";

      unitConfig = mkOption {
        type = unitConfigType;
        default = { };
        description = "Additional systemd [Unit] section options.";
      };
    };
  };

  # Type for a systemd timer unit
  timerOptions = {
    options = {
      description = mkOption {
        type = types.str;
        default = "";
        description = "Timer description.";
      };

      wantedBy = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Targets that want this timer.";
      };

      stopOnRemoval = stopOnRemovalOption;
      onlyManualStart = onlyManualStartOption;

      requiredBy = unitListOption "Targets that require this timer.";
      after = unitListOption "Units that must start before this timer.";
      before = unitListOption "Units that must start after this timer.";

      timerConfig = mkOption {
        type = unitConfigType;
        default = { };
        description = "Systemd [Timer] section options.";
      };
    }
    // commonUnitOptions;
  };

  # Type for a systemd slice unit
  sliceOptions = {
    options = {
      description = mkOption {
        type = types.str;
        default = "";
        description = "Slice description.";
      };

      stopOnRemoval = stopOnRemovalOption;
      onlyManualStart = onlyManualStartOption;

      wantedBy = unitListOption "Targets that want this slice.";
      requiredBy = unitListOption "Targets that require this slice.";
      after = unitListOption "Units that must start before this slice.";
      before = unitListOption "Units that must start after this slice.";

      sliceConfig = mkOption {
        type = unitConfigType;
        default = { };
        example = {
          MemoryMax = "2G";
          CPUWeight = 50;
        };
        description = "Systemd [Slice] section options (resource-control(5)).";
      };
    }
    // commonUnitOptions;
  };

  # Session variable value type — accepts string or list of strings
  sessionVarType = types.either types.str (types.listOf types.str);

  # Declarative enablement of a single unit file (keyed by unit file name).
  installLinkType = types.submodule {
    options = {
      wantedBy = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Units whose `.wants/` directory links to this unit.";
      };

      requiredBy = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Units whose `.requires/` directory links to this unit.";
      };
    };
  };

  # Build-time commands that populate one unit directory ("system" or "user")
  # of the /etc derivation: units shipped by packages, then the declarative
  # `.wants/` and `.requires/` links. Runs after all environment.etc entries
  # are in place, so generated units shadow packaged units of the same name.
  mkUnitTreeCommands =
    scope: links:
    let
      linkLines = concatStrings (
        mapAttrsToList (
          unit: l:
          concatMapStrings (
            t: "ekaosLinkUnit \"$unitDir\" wants ${escapeShellArg t} ${escapeShellArg unit}\n"
          ) (unique l.wantedBy)
          + concatMapStrings (
            t: "ekaosLinkUnit \"$unitDir\" requires ${escapeShellArg t} ${escapeShellArg unit}\n"
          ) (unique l.requiredBy)
        ) links
      );
    in
    ''
      unitDir="$out/etc/systemd/${scope}"
      mkdir -p "$unitDir"
      for pkg in ${concatMapStringsSep " " (p: escapeShellArg "${p}") cfg.packages}; do
        if [ -d "$pkg/lib/systemd/${scope}" ]; then
          ekaosLinkPackageUnits "$pkg/lib/systemd/${scope}" "$unitDir"
        fi
      done
      ${linkLines}
    '';

  # Generate a systemd service unit file from the service attrset
  mkServiceUnit =
    name: svc:
    let
      sc = svc.serviceConfig;
      # As in NixOS, strict checking writes the script with
      # writeShellApplication (errexit, nounset, pipefail and shellcheck).
      writeUnitScript =
        scriptName: text:
        let
          safeName = replaceStrings [ "\\" "@" ] [ "-" "_" ] scriptName;
        in
        if svc.enableStrictShellChecks then
          "${
            pkgs.writeShellApplication {
              name = safeName;
              inherit text;
            }
          }/bin/${safeName}"
        else
          # As in NixOS, unit scripts stop at the first failing command.
          "${pkgs.writeShellScript safeName ''
            set -e

            ${text}
          ''}";
      mkScript = suffix: writeUnitScript "${name}-${suffix}";
      execStart =
        if svc.script != null then
          [
            "${writeUnitScript name svc.script}${optionalString (svc.scriptArgs != "") " ${svc.scriptArgs}"}"
          ]
        else
          toList (sc.ExecStart or [ ]);
      # The lifecycle scripts come first, then any matching serviceConfig
      # entries, as in NixOS.
      execLines =
        key: suffix: text:
        optional (text != "") (mkScript suffix text) ++ toList (sc.${key} or [ ]);
      execs = filterAttrs (_: v: v != [ ]) {
        ExecStart = execStart;
        ExecStartPre = execLines "ExecStartPre" "pre-start" svc.preStart;
        ExecStartPost = execLines "ExecStartPost" "post-start" svc.postStart;
        ExecReload = execLines "ExecReload" "reload" svc.reload;
        ExecStop = execLines "ExecStop" "pre-stop" svc.preStop;
        ExecStopPost = execLines "ExecStopPost" "post-stop" svc.postStop;
      };
      serviceSection =
        removeAttrs sc [
          "ExecStart"
          "ExecStartPre"
          "ExecStartPost"
          "ExecReload"
          "ExecStop"
          "ExecStopPost"
        ]
        // execs;
      environment = mapAttrs (_: toString) (filterAttrs (_: v: v != null) svc.environment);
      envLines = mapAttrsToList (k: v: "Environment=\"${k}=${v}\"") environment;
      # systemd does not expand variables in Environment=, so the PATH is
      # spelled out: the requested packages, then the system profile.
      pathStr = unitPath.environmentLine {
        packages = svc.path;
        inherit environment;
      };
    in
    pkgs.writeText "${name}.service" ''
      [Unit]
      ${optionalString (svc.description != "") "Description=${svc.description}"}
      ${concatMapStringsSep "\n" (d: "After=${d}") svc.after}
      ${concatMapStringsSep "\n" (d: "Before=${d}") svc.before}
      ${concatMapStringsSep "\n" (d: "Wants=${d}") svc.wants}
      ${concatMapStringsSep "\n" (d: "Requires=${d}") svc.requires}
      ${concatMapStringsSep "\n" (d: "BindsTo=${d}") svc.bindsTo}
      ${concatMapStringsSep "\n" (d: "Conflicts=${d}") svc.conflicts}
      ${optionalString (svc.startLimitBurst != null) "StartLimitBurst=${toString svc.startLimitBurst}"}
      ${optionalString (
        svc.startLimitIntervalSec != null
      ) "StartLimitIntervalSec=${toString svc.startLimitIntervalSec}"}
      ${commonUnitLines svc}
      ${switchKeys.unitLines name svc}

      [Service]
      ${switchKeys.serviceLines svc}
      ${renderSection serviceSection}
      ${concatStringsSep "\n" envLines}
      ${pathStr}

      [Install]
      ${concatMapStringsSep "\n" (t: "WantedBy=${t}") svc.wantedBy}
      ${concatMapStringsSep "\n" (t: "RequiredBy=${t}") svc.requiredBy}
    '';

  # Generate a systemd socket unit file
  mkSocketUnit =
    name: sock:
    pkgs.writeText "${name}.socket" ''
      [Unit]
      ${optionalString (sock.description != "") "Description=${sock.description}"}
      ${concatMapStringsSep "\n" (d: "After=${d}") sock.after}
      ${concatMapStringsSep "\n" (d: "Before=${d}") sock.before}
      ${concatMapStringsSep "\n" (d: "Wants=${d}") sock.wants}
      ${concatMapStringsSep "\n" (d: "Requires=${d}") sock.requires}
      ${concatMapStringsSep "\n" (d: "BindsTo=${d}") sock.bindsTo}
      ${concatMapStringsSep "\n" (d: "Conflicts=${d}") sock.conflicts}
      ${commonUnitLines sock}
      ${switchKeys.unitLines name sock}

      [Socket]
      ${concatMapStringsSep "\n" (s: "ListenStream=${s}") sock.listenStreams}
      ${concatMapStringsSep "\n" (s: "ListenDatagram=${s}") sock.listenDatagrams}
      ${renderSection sock.socketConfig}

      [Install]
      ${concatMapStringsSep "\n" (t: "WantedBy=${t}") sock.wantedBy}
      ${concatMapStringsSep "\n" (t: "RequiredBy=${t}") sock.requiredBy}
    '';

  # Generate a systemd target drop-in for wants/requires
  mkTargetDropIn =
    name: tgt:
    pkgs.writeText "${name}.conf" ''
      [Unit]
      ${optionalString (tgt.description != "") "Description=${tgt.description}"}
      ${optionalString (
        tgt.documentation != [ ]
      ) "Documentation=${concatStringsSep " " tgt.documentation}"}
      ${concatMapStringsSep "\n" (u: "Wants=${u}") tgt.wants}
      ${concatMapStringsSep "\n" (u: "Requires=${u}") tgt.requires}
      ${concatMapStringsSep "\n" (u: "BindsTo=${u}") tgt.bindsTo}
      ${concatMapStringsSep "\n" (u: "PartOf=${u}") tgt.partOf}
      ${concatMapStringsSep "\n" (u: "Conflicts=${u}") tgt.conflicts}
      ${concatMapStringsSep "\n" (u: "After=${u}") tgt.after}
      ${concatMapStringsSep "\n" (u: "Before=${u}") tgt.before}
      ${renderSection (tgt.unitConfig or { })}
    '';

  # Generate a systemd timer unit file
  mkTimerUnit =
    name: tmr:
    pkgs.writeText "${name}.timer" ''
      [Unit]
      ${optionalString (tmr.description != "") "Description=${tmr.description}"}
      ${concatMapStringsSep "\n" (d: "After=${d}") tmr.after}
      ${concatMapStringsSep "\n" (d: "Before=${d}") tmr.before}
      ${commonUnitLines tmr}
      ${switchKeys.unitLines name tmr}

      [Timer]
      ${renderSection tmr.timerConfig}

      [Install]
      ${concatMapStringsSep "\n" (t: "WantedBy=${t}") tmr.wantedBy}
      ${concatMapStringsSep "\n" (t: "RequiredBy=${t}") tmr.requiredBy}
    '';

  # Generate a systemd slice unit file
  mkSliceUnit =
    name: slc:
    pkgs.writeText "${name}.slice" ''
      [Unit]
      ${optionalString (slc.description != "") "Description=${slc.description}"}
      ${concatMapStringsSep "\n" (d: "After=${d}") slc.after}
      ${concatMapStringsSep "\n" (d: "Before=${d}") slc.before}
      ${commonUnitLines slc}
      ${switchKeys.unitLines name slc}

      [Slice]
      ${renderSection slc.sliceConfig}

      [Install]
      ${concatMapStringsSep "\n" (t: "WantedBy=${t}") slc.wantedBy}
      ${concatMapStringsSep "\n" (t: "RequiredBy=${t}") slc.requiredBy}
    '';

  # Switch-engine settings for units this configuration does not generate
  # (units shipped by packages), written as drop-ins.
  switchOverrideOptions = {
    options = {
      restartIfChanged = mkOption {
        type = types.bool;
        default = true;
        description = "See systemd.services.<name>.restartIfChanged.";
      };
      reloadIfChanged = mkOption {
        type = types.bool;
        default = false;
        description = "See systemd.services.<name>.reloadIfChanged.";
      };
      stopIfChanged = mkOption {
        type = types.bool;
        default = true;
        description = "See systemd.services.<name>.stopIfChanged.";
      };
      stopOnReconfiguration = mkOption {
        type = types.bool;
        default = false;
        description = "Whether the switch engine stops this unit (usually a target) before activation.";
      };
      restartTriggers = triggersOption "restart";
      reloadTriggers = triggersOption "reload";
      stopOnRemoval = stopOnRemovalOption;
      onlyManualStart = onlyManualStartOption;
    };
  };

  mkSwitchOverride =
    unit: ov:
    let
      unitLines = switchKeys.unitLines unit ov;
      serviceLines = switchKeys.serviceLines ov;
    in
    pkgs.writeText "${unit}-ekaos-switch.conf" (
      optionalString (unitLines != "") ''
        [Unit]
        ${unitLines}
      ''
      + optionalString (hasSuffix ".service" unit && serviceLines != "") ''
        [Service]
        ${serviceLines}
      ''
    );

  # Every unit generated by this module, keyed by "<scope>/<unit name>".
  generatedUnits =
    let
      gen =
        scope: suffix: mk: units:
        mapAttrs' (
          name: u:
          nameValuePair "${scope}/${name}.${suffix}" {
            inherit scope;
            name = "${name}.${suffix}";
            file = mk name u;
            inherit (u) overrideStrategy;
          }
        ) units;
    in
    gen "system" "service" mkServiceUnit enabledSystemServices
    // gen "system" "socket" mkSocketUnit cfg.sockets
    // gen "system" "timer" mkTimerUnit cfg.timers
    // gen "system" "slice" mkSliceUnit cfg.slices
    // gen "user" "service" mkServiceUnit enabledUserServices
    // gen "user" "socket" mkSocketUnit cfg.user.sockets
    // gen "user" "slice" mkSliceUnit cfg.user.slices;

  # Filter to enabled services
  enabledSystemServices = filterAttrs (_: svc: svc.enable) cfg.services;
  enabledUserServices = filterAttrs (_: svc: svc.enable) cfg.user.services;

in

{
  options = {
    # Alias for systemd.defaultTarget (used by some ekapkgs modules)
    systemd.defaultUnit = mkOption {
      type = types.str;
      default = config.systemd.defaultTarget;
      description = "Alias for systemd.defaultTarget.";
    };

    # Packages that ship systemd unit files to be installed
    systemd.packages = mkOption {
      type = types.listOf types.package;
      default = [ ];
      description = ''
        Packages whose systemd unit files are installed to /etc/systemd/.
        Unit files are discovered from lib/systemd/system/ and
        lib/systemd/user/ within each package.
      '';
    };

    # Declarative enablement links, keyed by unit file name. Every module that
    # generates a unit with [Install] WantedBy=/RequiredBy= should also
    # register it here; [Install] alone has no effect without
    # `systemctl enable`.
    systemd.install = {
      system = mkOption {
        type = types.attrsOf installLinkType;
        default = { };
        internal = true;
        example = literalExpression ''{ "crond.service".wantedBy = [ "multi-user.target" ]; }'';
        description = ''
          Enablement links for system units, created as
          `/etc/systemd/system/<target>.wants/<unit>` (or `.requires/`).
        '';
      };

      user = mkOption {
        type = types.attrsOf installLinkType;
        default = { };
        internal = true;
        description = ''
          Enablement links for user units, created as
          `/etc/systemd/user/<target>.wants/<unit>` (or `.requires/`).
        '';
      };
    };

    systemd.generatedUnits = mkOption {
      type = types.attrsOf types.unspecified;
      internal = true;
      readOnly = true;
      default = generatedUnits;
      description = ''
        The units generated from systemd.*, keyed by "<scope>/<unit name>"
        (e.g. "system/foo.service"): { scope, name, file, overrideStrategy }.
        `file` is the rendered unit (a writeText derivation with `.text`).
      '';
    };

    systemd.enableStrictShellChecks = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Default for systemd.services.<name>.enableStrictShellChecks (and
        user services): shellcheck the generated unit scripts and run them
        with errexit, nounset and pipefail.
      '';
    };

    # System services
    systemd.services = mkOption {
      type = types.attrsOf (types.submodule serviceOptions);
      default = { };
      description = "Systemd system service definitions.";
    };

    # Timers
    systemd.switchOverrides = mkOption {
      type = types.attrsOf (types.submodule switchOverrideOptions);
      default = { };
      example = literalExpression ''
        {
          "getty@.service".restartIfChanged = false;
          "dbus.service".reloadIfChanged = true;
          "local-fs.target".stopOnReconfiguration = true;
        }
      '';
      description = ''
        Switch-engine settings for system units that are not generated by
        this configuration, keyed by full unit name (templates apply to all
        instances). Each entry becomes the drop-in
        /etc/systemd/system/<unit>.d/50-ekaos-switch.conf.
      '';
    };

    systemd.timers = mkOption {
      type = types.attrsOf (types.submodule timerOptions);
      default = { };
      description = "Systemd timer definitions.";
    };

    systemd.sockets = mkOption {
      type = types.attrsOf (types.submodule socketOptions);
      default = { };
      description = "Systemd system socket definitions.";
    };

    systemd.slices = mkOption {
      type = types.attrsOf (types.submodule sliceOptions);
      default = { };
      example = literalExpression ''{ builds.sliceConfig.MemoryMax = "8G"; }'';
      description = ''
        Systemd system slice definitions. Assign services to a slice with
        `serviceConfig.Slice = "<name>.slice"`. A slice systemd already
        ships (e.g. system.slice) gets these settings as a drop-in.
      '';
    };

    systemd.targets = mkOption {
      type = types.attrsOf (types.submodule targetOptions);
      default = { };
      description = ''
        Systemd system target definitions. A target that a package or systemd
        itself already provides (e.g. multi-user.target) gets these settings
        as a drop-in; any other name becomes a new target unit.
      '';
    };

    # User services, sockets, and targets
    systemd.user = {
      services = mkOption {
        type = types.attrsOf (types.submodule serviceOptions);
        default = { };
        description = "Systemd user service definitions.";
      };

      sockets = mkOption {
        type = types.attrsOf (types.submodule socketOptions);
        default = { };
        description = "Systemd user socket definitions.";
      };

      slices = mkOption {
        type = types.attrsOf (types.submodule sliceOptions);
        default = { };
        description = "Systemd user slice definitions.";
      };

      targets = mkOption {
        type = types.attrsOf (types.submodule targetOptions);
        default = { };
        description = "Systemd user target definitions (drop-ins).";
      };
    };

    # Session environment variables (set in user sessions via systemd environment.d)
    environment.sessionVariables = mkOption {
      type = types.attrsOf sessionVarType;
      default = { };
      example = literalExpression ''
        {
          EDITOR = "vim";
          GIO_EXTRA_MODULES = [ "''${pkgs.glib-networking}/lib/gio/modules" ];
        }
      '';
      description = ''
        Environment variables set in user login sessions.
        Values can be strings or lists of strings (joined with `:` as separator).
      '';
    };
  };

  config = {
    # Sync defaultUnit → defaultTarget
    systemd.defaultTarget = mkDefault cfg.defaultUnit;

    # Units shipped by systemd.packages, and the units generated here, are
    # placed into the unit trees at build time (see etcBuildCommands below).
    environment.etc = mkMerge [
      # Switch-engine drop-ins for package units
      (listToAttrs (
        mapAttrsToList (
          unit: ov:
          nameValuePair "systemd/system/${unit}.d/50-ekaos-switch.conf" {
            source = mkSwitchOverride unit ov;
          }
        ) cfg.switchOverrides
      ))

      # Generated user target drop-ins
      (listToAttrs (
        mapAttrsToList (
          name: tgt:
          nameValuePair "systemd/user/${name}.target.d/ekaos.conf" {
            source = mkTargetDropIn name tgt;
          }
        ) cfg.user.targets
      ))

      # Session variables via environment.d
      (mkIf (config.environment.sessionVariables != { }) {
        "environment.d/50-ekaos.conf".text = concatStringsSep "\n" (
          mapAttrsToList (
            name: value:
            let
              strValue = if isList value then concatStringsSep ":" value else toString value;
            in
            "${name}=${strValue}"
          ) config.environment.sessionVariables
        );
      })
    ];

    # Declarative enablement for the units generated by this module.
    systemd.install.system = mkMerge [
      (mapAttrs' (
        name: svc: nameValuePair "${name}.service" { inherit (svc) wantedBy requiredBy; }
      ) enabledSystemServices)
      (mapAttrs' (
        name: tmr: nameValuePair "${name}.timer" { inherit (tmr) wantedBy requiredBy; }
      ) cfg.timers)
      (mapAttrs' (
        name: sock: nameValuePair "${name}.socket" { inherit (sock) wantedBy requiredBy; }
      ) cfg.sockets)
      (mapAttrs' (
        name: tgt: nameValuePair "${name}.target" { inherit (tgt) wantedBy requiredBy; }
      ) cfg.targets)
      (mapAttrs' (
        name: slc: nameValuePair "${name}.slice" { inherit (slc) wantedBy requiredBy; }
      ) cfg.slices)
    ];

    # services.<name>.startAt -> a timer of the same name
    systemd.timers = mapAttrs (name: svc: {
      wantedBy = [ "timers.target" ];
      timerConfig.OnCalendar = svc.startAt;
    }) (filterAttrs (_: svc: svc.startAt != [ ] && svc.startAt != "") enabledSystemServices);

    systemd.install.user = mkMerge [
      (mapAttrs' (
        name: svc: nameValuePair "${name}.service" { inherit (svc) wantedBy requiredBy; }
      ) enabledUserServices)
      (mapAttrs' (
        name: sock: nameValuePair "${name}.socket" { inherit (sock) wantedBy; }
      ) cfg.user.sockets)
      (mapAttrs' (
        name: slc: nameValuePair "${name}.slice" { inherit (slc) wantedBy requiredBy; }
      ) cfg.user.slices)
    ];

    # Build the system and user unit trees inside the /etc derivation.
    environment.etcBuildCommands = ''
      # Link one enablement symlink: <dir>/<target>.<wants|requires>/<unit> -> ../<unit>
      ekaosLinkUnit() {
        mkdir -p "$1/$3.$2"
        ln -sfn "../$4" "$1/$3.$2/$4"
      }

      # Link units shipped by a package, without shadowing units already in
      # the tree. Packaged .wants/ and .requires/ directories are skipped so
      # that adding a package never enables units implicitly.
      ekaosLinkPackageUnits() {
        for unit in "$1"/*; do
          [ -e "$unit" ] || [ -L "$unit" ] || continue
          name=''${unit##*/}
          case "$name" in
            *.wants | *.requires) continue ;;
          esac
          if [ ! -e "$2/$name" ] && [ ! -L "$2/$name" ]; then
            ln -s "$unit" "$2/$name"
          fi
        done
      }

      ${mkUnitTreeCommands "system" cfg.install.system}
      ${mkUnitTreeCommands "user" cfg.install.user}

      # Generated units go in after the packaged ones: a unit whose name
      # already exists in the tree becomes a drop-in (see overrideStrategy).
      # systemd's own units are found through its built-in search path, not
      # the tree, so they count as existing as well.
      ekaosUnitExists() {
        [ -e "$1/$2" ] || [ -L "$1/$2" ] || [ -e "${cfg.package}/example/systemd/$3/$2" ]
      }
      ekaosPlaceUnit() {
        local dir=$1 name=$2 src=$3 strategy=$4 scope=$5
        if [ "$strategy" = asDropin ] || ekaosUnitExists "$dir" "$name" "$scope"; then
          mkdir -p "$dir/$name.d"
          ln -sfn "$src" "$dir/$name.d/overrides.conf"
        else
          ln -s "$src" "$dir/$name"
        fi
      }
      ${concatStrings (
        mapAttrsToList (
          _: u:
          "ekaosPlaceUnit \"$out/etc/systemd/${u.scope}\" ${escapeShellArg u.name} ${u.file} ${u.overrideStrategy} ${u.scope}\n"
        ) generatedUnits
      )}

      # System targets: a drop-in for targets that already exist in the tree
      # (shipped by systemd or a package), a new unit otherwise.
      ${concatStrings (
        mapAttrsToList (name: tgt: ''
          t="$out/etc/systemd/system/${name}.target"
          if ekaosUnitExists "$out/etc/systemd/system" ${escapeShellArg "${name}.target"} system; then
            mkdir -p "$t.d"
            cp ${mkTargetDropIn name tgt} "$t.d/ekaos.conf"
          else
            cp ${mkTargetDropIn name tgt} "$t"
          fi
        '') cfg.targets
      )}
    '';
  };
}
