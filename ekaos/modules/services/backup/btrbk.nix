# btrbk — btrfs snapshot and backup tool
{
  config,
  pkgs,
  lib,
  ...
}:
let
  inherit (lib)
    mkDefault
    concatLists
    concatMap
    concatMapStringsSep
    concatStringsSep
    escapeShellArgs
    filterAttrs
    getAttr
    isAttrs
    literalExpression
    mapAttrs'
    mapAttrsToList
    mkIf
    mkOption
    optional
    optionalString
    sortOn
    types
    ;

  # The priority of an option or section.
  # The configurations format are order-sensitive. Pairs are added as children of
  # the last sections if possible, otherwise, they start a new section.
  # We sort them in topological order:
  # 1. Leaf pairs.
  # 2. Sections that may contain (1).
  # 3. Sections that may contain (1) or (2).
  # 4. Etc.
  prioOf =
    { name, value }:
    if !isAttrs value then
      0 # Leaf options.
    else
      {
        target = 1; # Contains: options.
        subvolume = 2; # Contains: options, target.
        volume = 3; # Contains: options, target, subvolume.
      }
      .${name} or (throw "Unknow section '${name}'");

  genConfig' = set: concatStringsSep "\n" (genConfig set);
  genConfig =
    set:
    let
      pairs = mapAttrsToList (name: value: { inherit name value; }) set;
      sortedPairs = sortOn prioOf pairs;
    in
    concatMap genPair sortedPairs;
  genSection =
    sec: secName: value:
    [ "${sec} ${secName}" ] ++ map (x: " " + x) (genConfig value);
  genPair =
    { name, value }:
    if !isAttrs value then
      [ "${name} ${value}" ]
    else
      concatLists (mapAttrsToList (genSection name) value);

  # EkaOS's sudo rules take a single comma separated command list.
  sudoCommands = [
    "${pkgs.btrfs-progs}/bin/btrfs"
    "${pkgs.coreutils}/bin/mkdir"
    "${pkgs.coreutils}/bin/readlink"
    # for ssh, they are not the same than the one hard coded in ${pkgs.btrbk}
    "/run/current-system/sw/bin/btrfs"
    "/run/current-system/sw/bin/mkdir"
    "/run/current-system/sw/bin/readlink"
  ];

  sudoRule = {
    users = "btrbk";
    commands = concatStringsSep ", " sudoCommands;
    nopasswd = true;
  };

  # TODO(ekaos): NixOS also supports security.sudo-rs and security.doas,
  # neither of which exists in EkaOS yet.
  sudo_doas =
    if config.security.sudo.enable then
      "sudo"
    else
      throw "The btrbk module needs security.sudo enabled in the configuration";

  sudoShim = pkgs.writeShellScriptBin "sudo" ''
    exec ${config.security.wrapperDir}/sudo "$@"
  '';

  addDefaults = settings: { backend = "btrfs-progs-${sudo_doas}"; } // settings;

  mkConfigFile =
    name: settings:
    pkgs.writeTextFile {
      name = "btrbk-${name}.conf";
      text = genConfig' (addDefaults settings);
      checkPhase = ''
        set +e
        ${pkgs.btrbk}/bin/btrbk -c $out dryrun
        # According to btrbk(1), exit status 2 means parse error
        # for CLI options or the config file.
        if [[ $? == 2 ]]; then
          echo "Btrbk configuration is invalid:"
          cat $out
          exit 1
        fi
        set -e
      '';
    };

  streamCompressMap = {
    gzip = pkgs.gzip;
    pigz = pkgs.pigz;
    bzip2 = pkgs.bzip2;
    pbzip2 = pkgs.pbzip2;
    bzip3 = pkgs.bzip3;
    xz = pkgs.xz;
    lzo = pkgs.lzo;
    lz4 = pkgs.lz4;
    zstd = pkgs.zstd;
  };

  cfg = config.services.btrbk;
  sshEnabled = cfg.sshAccess != [ ];
  serviceEnabled = cfg.instances != { };
in
{
  options = {
    services.btrbk = {
      extraPackages = mkOption {
        description = ''
          Extra packages for btrbk, like compression utilities for `stream_compress`.

          **Note**: This option will get deprecated in future releases.
          Required compression programs will get automatically provided to btrbk
          depending on configured compression method in
          `services.btrbk.instances.<name>.settings` option.
        '';
        type = types.listOf types.package;
        default = [ ];
        example = literalExpression "[ pkgs.xz ]";
      };
      niceness = mkOption {
        description = "Niceness for local instances of btrbk. Also applies to remote ones connecting via ssh when positive.";
        type = types.ints.between (-20) 19;
        default = 10;
      };
      ioSchedulingClass = mkOption {
        description = "IO scheduling class for btrbk (see {manpage}`ionice(1)` for a quick description). Applies to local instances, and remote ones connecting by ssh if set to idle.";
        type = types.enum [
          "idle"
          "best-effort"
          "realtime"
        ];
        default = "best-effort";
      };
      instances = mkOption {
        description = "Set of btrbk instances. The instance named `btrbk` is the default one.";
        type =
          with types;
          attrsOf (submodule {
            options = {
              onCalendar = mkOption {
                type = types.nullOr types.str;
                default = "daily";
                description = ''
                  How often this btrbk instance is started. See {manpage}`systemd.time(7)` for more information about the format.
                  Setting it to null disables the timer, thus this instance can only be started manually.
                '';
              };
              snapshotOnly = mkOption {
                type = types.bool;
                default = false;
                description = ''
                  Whether to run in snapshot only mode. This skips backup creation and deletion steps.
                  Useful when you want to manually backup to an external drive that might not always be connected.
                  Use `btrbk -c /path/to/conf resume` to trigger manual backups.
                  More examples [here](https://github.com/digint/btrbk#example-backups-to-usb-disk).
                  See also `snapshot` subcommand in {manpage}`btrbk(1)`.
                '';
              };
              settings = mkOption {
                type = types.submodule {
                  freeformType =
                    let
                      t = types.attrsOf (
                        types.either types.str (t // { description = "instances of this type recursively"; })
                      );
                    in
                    t;
                  options = {
                    stream_compress = mkOption {
                      description = ''
                        Compress the btrfs send stream before transferring it from/to remote locations using a
                        compression command.
                      '';
                      type = types.enum [
                        "gzip"
                        "pigz"
                        "bzip2"
                        "pbzip2"
                        "bzip3"
                        "xz"
                        "lzo"
                        "lz4"
                        "zstd"
                        "no"
                      ];
                      default = "no";
                    };
                  };
                };
                default = { };
                example = {
                  snapshot_preserve_min = "2d";
                  snapshot_preserve = "14d";
                  volume = {
                    "/mnt/btr_pool" = {
                      target = "/mnt/btr_backup/mylaptop";
                      subvolume = {
                        "rootfs" = { };
                        "home" = {
                          snapshot_create = "always";
                        };
                      };
                    };
                  };
                };
                description = "configuration options for btrbk. Nested attrsets translate to subsections.";
              };
            };
          });
        default = { };
      };
      sshAccess = mkOption {
        description = "SSH keys that should be able to make or push snapshots on this system remotely with btrbk";
        type =
          with types;
          listOf (submodule {
            options = {
              key = mkOption {
                type = str;
                description = "SSH public key allowed to login as user `btrbk` to run remote backups.";
              };
              roles = mkOption {
                type = listOf (enum [
                  "info"
                  "source"
                  "target"
                  "delete"
                  "snapshot"
                  "send"
                  "receive"
                ]);
                example = [
                  "source"
                  "info"
                  "send"
                ];
                description = "What actions can be performed with this SSH key. See ssh_filter_btrbk(1) for details";
              };
              extraArgs = mkOption {
                type = listOf str;
                description = "Additional arguments to pass to ssh_filter_btrbk";
                default = [ ];
                example = [
                  "--log"
                  "--restrict-path <path>"
                ];
              };
            };
          });
        default = [ ];
      };
    };

  };
  config = mkIf (sshEnabled || serviceEnabled) {

    environment.systemPackages = [ pkgs.btrbk ] ++ cfg.extraPackages;

    security.sudo.extraRules = mkIf (sudo_doas == "sudo") [ sudoRule ];

    users.users.btrbk = {
      isSystemUser = true;
      # ssh needs a home directory
      homeDirectory = "/var/lib/btrbk";
      uid = mkDefault config.ids.uids.btrbk;
      createHome = true;
      shell = "${pkgs.bash}/bin/bash";
      group = "btrbk";
      openssh.authorizedKeys.keys = map (
        v:
        let
          options = concatMapStringsSep " " (x: "--" + x) v.roles;
          ioniceClass =
            {
              "idle" = 3;
              "best-effort" = 2;
              "realtime" = 1;
            }
            .${cfg.ioSchedulingClass};
          sudo_doas_flag = "--${sudo_doas}";
        in
        ''command="${pkgs.util-linux}/bin/ionice -t -c ${toString ioniceClass} ${
          optionalString (cfg.niceness >= 1) "${pkgs.coreutils}/bin/nice -n ${toString cfg.niceness}"
        } ${pkgs.btrbk}/share/btrbk/scripts/ssh_filter_btrbk.sh ${sudo_doas_flag} ${options} ${escapeShellArgs v.extraArgs}" ${v.key}''
      ) cfg.sshAccess;
    };
    users.groups.btrbk.gid = mkDefault config.ids.gids.btrbk;
    tmpfiles.rules = [
      {
        type = "directory";
        path = "/var/lib/btrbk";
        mode = "0750";
        user = "btrbk";
        group = "btrbk";
      }
      {
        type = "directory";
        path = "/var/lib/btrbk/.ssh";
        mode = "0700";
        user = "btrbk";
        group = "btrbk";
      }
      {
        type = "file";
        path = "/var/lib/btrbk/.ssh/config";
        mode = "0700";
        user = "btrbk";
        group = "btrbk";
        content = "StrictHostKeyChecking=accept-new";
      }
    ];
    environment.etc = mapAttrs' (name: instance: {
      name = "btrbk/${name}.conf";
      value.source = mkConfigFile name instance.settings;
    }) cfg.instances;
    systemd.services = mapAttrs' (name: instance: {
      name = "btrbk-${name}";
      value = {
        description = "Takes BTRFS snapshots and maintains retention policies.";
        unitConfig.Documentation = "man:btrbk(1)";
        # NixOS puts "/run/wrappers" on PATH; EkaOS's path option only takes
        # packages, so a small shim forwards to the setuid sudo wrapper.
        path = [
          sudoShim
        ]
        ++ cfg.extraPackages
        ++ optional (instance.settings.stream_compress != "no") (
          getAttr instance.settings.stream_compress streamCompressMap
        );
        serviceConfig = {
          User = "btrbk";
          Group = "btrbk";
          Type = "oneshot";
          ExecStart = "${pkgs.btrbk}/bin/btrbk -c /etc/btrbk/${name}.conf ${
            if instance.snapshotOnly then "snapshot" else "run"
          }";
          Nice = cfg.niceness;
          IOSchedulingClass = cfg.ioSchedulingClass;
          StateDirectory = "btrbk";
        };
      };
    }) cfg.instances;

    systemd.timers = mapAttrs' (name: instance: {
      name = "btrbk-${name}";
      value = {
        description = "Timer to take BTRFS snapshots and maintain retention policies.";
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = instance.onCalendar;
          AccuracySec = "10min";
          Persistent = true;
        };
      };
    }) (filterAttrs (name: instance: instance.onCalendar != null) cfg.instances);
  };

}
