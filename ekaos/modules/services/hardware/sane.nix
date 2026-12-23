# SANE scanner support, plus the optional saned network daemon
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.hardware.sane;
  sanedCfg = config.services.saned;

  # TODO(ekaos): sane-backends has no scanSnapDriversUnfree override and
  # sane-drivers.epjitsu is not packaged, so hardware.sane.drivers.scanSnap
  # is not ported.
  pkg = cfg.backends-package;
  enabled = cfg.enable || sanedCfg.enable;

  dllConf =
    let
      disableBackend = backend: ''
        grep -w -q '${backend}' $out || { echo '${backend} is not a default plugin in /etc/sane.d/dll.conf'; exit 1; }
        sed -i 's/\b${backend}\b/# ${backend} disabled by ekaos config/' $out
      '';
    in
    pkgs.runCommand "sane-dll.conf" { } ''
      cp ${pkg}/etc/sane.d/dll.conf $out
      ${lib.concatMapStrings disableBackend cfg.disabledDefaultBackends}
    '';

  getBackendNames =
    backend:
    backend.saneBackendNames or (throw ''
      ${backend} is configured as a SANE backend, but does not set `passthru.saneBackendNames`.

      Set `passthru.saneBackendNames` to a list of SANE backend names it provides.
    '');
  extraBackendNames = builtins.concatMap getBackendNames cfg.extraBackends;
in
{
  options = {
    hardware.sane.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Enable support for SANE scanners.

        ::: {.note}
        Users in the "scanner" group will gain access to the scanner, or the "lp" group if it's also a printer.
        :::
      '';
    };

    hardware.sane.backends-package = lib.mkPackageOption pkgs "sane-backends" { };

    hardware.sane.extraBackends = lib.mkOption {
      type = lib.types.listOf lib.types.path;
      default = [ ];
      description = ''
        Packages providing extra SANE backends to enable.

        The package needs to provide the `passthru.saneBackendNames` attribute,
        containing a list of backend names.
      '';
      example = lib.literalExpression "[ pkgs.hplipWithPlugin pkgs.sane-airscan ]";
    };

    hardware.sane.disabledDefaultBackends = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "v4l" ];
      description = ''
        Names of backends which are enabled by default but should be disabled.
        See `/etc/sane.d/dll.conf` for the list of possible names.
      '';
    };

    hardware.sane.netConf = lib.mkOption {
      type = lib.types.lines;
      default = "";
      example = "192.168.0.16";
      description = ''
        Network hosts that should be probed for remote scanners.
      '';
    };

    hardware.sane.openFirewall = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Open ports needed for discovery of scanners on the local network, e.g.
        needed for Canon scanners (BJNP protocol).
      '';
    };

    services.saned = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Enable saned network daemon for remote connection to scanners.

          saned would be run from `scanner` user; to allow
          access to hardware that doesn't have `scanner` group
          you should add needed groups to this user.
        '';
      };

      extraConfig = lib.mkOption {
        type = lib.types.lines;
        default = "";
        example = "192.168.0.0/24";
        description = ''
          Extra saned configuration lines.
        '';
      };

      description = lib.mkOption {
        type = lib.types.str;
        default = "Scanner Service";
        description = "Service description";
      };

      command = lib.mkOption {
        type = lib.types.str;
        internal = true;
        description = "Command to run (set automatically)";
      };

      args = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        internal = true;
        default = [ ];
        description = "Command arguments (set automatically)";
      };

      user = lib.mkOption {
        type = lib.types.str;
        default = "scanner";
        description = "User to run saned as.";
      };

      group = lib.mkOption {
        type = lib.types.str;
        default = "scanner";
        description = "Group to run saned as.";
      };

      restartPolicy = lib.mkOption {
        type = lib.types.str;
        default = "on-failure";
        description = "Restart policy";
      };

      systemd = lib.mkOption {
        type = lib.types.attrsOf lib.types.anything;
        default = { };
        description = "Systemd-specific options";
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf enabled {
      environment.systemPackages = [ pkg ] ++ cfg.extraBackends;
      environment.etc = {
        "sane.d/dll.conf" = lib.mkIf (cfg.disabledDefaultBackends != [ ]) {
          source = dllConf;
        };
        "sane.d/net.conf" = lib.mkIf (cfg.netConf != "" || sanedCfg.enable) {
          text = ''
            ${lib.optionalString sanedCfg.enable "localhost"}
            ${cfg.netConf}
          '';
        };
        "sane.d/saned.conf" = lib.mkIf sanedCfg.enable {
          text = ''
            localhost
            ${sanedCfg.extraConfig}
          '';
        };
        "sane.d/dll.d/ekaos.conf" = lib.mkIf (extraBackendNames != [ ]) {
          text = lib.concatStringsSep "\n" extraBackendNames;
        };
      };
      services.udev.packages = [ pkg ] ++ cfg.extraBackends;
      # sane sets up udev rules that tag scanners with `uaccess`. This way, physically logged in users
      # can access them without belonging to the `scanner` group. However, the `scanner` user used by saned
      # does not have a real logind seat, so `uaccess` is not enough.
      services.udev.extraRules = ''
        ENV{DEVNAME}!="", ENV{libsane_matched}=="yes", RUN+="${lib.getBin pkgs.acl}/bin/setfacl -m g:scanner:rw $env{DEVNAME}"
      '';

      users.groups.scanner.gid = lib.mkDefault config.ids.gids.scanner;
      networking.firewall.allowedUDPPorts = lib.mkIf cfg.openFirewall [ 8612 ];

      tmpfiles.rules = [
        {
          type = "directory";
          path = "/var/lock/sane";
          mode = "0770";
          user = "root";
          group = "scanner";
        }
      ];
    })

    (lib.mkIf sanedCfg.enable {
      # NixOS socket-activates one saned@ instance per connection
      # (Accept=yes); ekaos services have no templated units, so saned runs
      # in its own standalone listening mode on port 6566 instead.
      # TODO(ekaos): load the nf_conntrack_sane helper once the firewall
      # supports connectionTrackingModules, for saned's data connections.
      services.saned = {
        command = "${pkg}/bin/saned";
        args = [
          "-l"
          "-e"
        ];
        systemd = {
          wantedBy = [ "multi-user.target" ];
          after = [ "network.target" ];
        };
      };

      users.users.scanner = {
        isSystemUser = true;
        uid = lib.mkDefault config.ids.uids.scanner;
        group = "scanner";
        extraGroups = [ "lp" ];
      };
    })
  ];
}
