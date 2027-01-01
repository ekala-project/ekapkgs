# libvirtd — virtualization management daemon
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.virtualisation.libvirtd;

  helperServiceOptions = description: {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to enable the ${description}.";
    };
    description = mkOption {
      type = types.str;
      default = description;
      description = "Service description.";
    };
    command = mkOption {
      type = types.str;
      internal = true;
      description = "Command to run (set automatically).";
    };
    args = mkOption {
      type = types.listOf types.str;
      internal = true;
      default = [ ];
      description = "Command arguments (set automatically).";
    };
    user = mkOption {
      type = types.str;
      default = "root";
      description = "User to run service as.";
    };
    restartPolicy = mkOption {
      type = types.str;
      default = "on-failure";
      description = "Restart policy.";
    };
    systemd = mkOption {
      type = types.attrsOf types.anything;
      default = { };
      description = "Systemd-specific options.";
    };
  };

  # Daemons started without socket activation create their own sockets
  # under /run/libvirt.
  helperService = name: {
    enable = true;
    command = "${cfg.package}/bin/${name}";
    user = "root";
    restartPolicy = "on-failure";
    systemd = {
      wantedBy = [ "multi-user.target" ];
      before = [ "libvirtd.service" ];
    };
  };
in

{
  options = {
    virtualisation.libvirtd = {
      enable = mkOption {
        type = types.bool;
        default = false;
        description = ''
          Whether to enable libvirtd for managing VMs (KVM/QEMU).
        '';
      };

      package = mkOption {
        type = types.package;
        default = pkgs.libvirt or (throw "libvirt package not available");
        defaultText = literalExpression "pkgs.libvirt";
        description = "The libvirt package to use.";
      };

      qemu.package = mkOption {
        type = types.package;
        default = pkgs.qemu;
        defaultText = literalExpression "pkgs.qemu";
        description = ''
          QEMU package whose emulators libvirtd runs. Its binaries are linked
          into /run/libvirt/nix-emulators, the stable path that the libvirt
          package puts on libvirtd's PATH and that guest XML refers to.
        '';
      };

      enableKVM = mkOption {
        type = types.bool;
        default = true;
        description = "Whether to enable KVM hardware acceleration.";
      };

      allowedBridges = mkOption {
        type = types.listOf types.str;
        default = [ "virbr0" ];
        description = ''
          Bridge interfaces that unprivileged guests (qemu:///session) may
          attach to through qemu-bridge-helper. Written to
          /etc/qemu/bridge.conf as `allow` lines.
        '';
      };

      onBoot = mkOption {
        type = types.enum [
          "ignore"
          "start"
        ];
        default = "start";
        description = ''
          Passed to libvirt-guests as ON_BOOT. `start` restarts the guests
          that were running (or suspended) at the last shutdown; `ignore`
          only starts guests marked for autostart.
        '';
      };

      onShutdown = mkOption {
        type = types.enum [
          "shutdown"
          "suspend"
        ];
        default = "suspend";
        description = ''
          Passed to libvirt-guests as ON_SHUTDOWN: whether running guests are
          suspended (managed save) or shut down when the host stops.
        '';
      };

      extraConfig = mkOption {
        type = types.lines;
        default = "";
        example = ''
          unix_sock_group = "libvirt"
          unix_sock_rw_perms = "0770"
        '';
        description = ''
          Contents of the libvirtd.conf passed to libvirtd with `--config`.
          When empty, libvirtd reads /var/lib/libvirt/libvirtd.conf (the
          package's sysconfdir) as before.
        '';
      };
    };

    services.libvirtd = {
      enable = mkOption {
        type = types.bool;
        default = false;
        description = "Whether to enable the libvirtd service.";
      };
      description = mkOption {
        type = types.str;
        default = "Libvirt Virtualization Daemon";
        description = "Service description.";
      };
      command = mkOption {
        type = types.str;
        internal = true;
        description = "Command to run (set automatically).";
      };
      args = mkOption {
        type = types.listOf types.str;
        internal = true;
        default = [ ];
        description = "Command arguments (set automatically).";
      };
      user = mkOption {
        type = types.str;
        default = "root";
        description = "User to run service as.";
      };
      restartPolicy = mkOption {
        type = types.str;
        default = "on-failure";
        description = "Restart policy.";
      };
      preStart = mkOption {
        type = types.lines;
        default = "";
        internal = true;
        description = "Pre-start script (set automatically).";
      };
      systemd = mkOption {
        type = types.attrsOf types.anything;
        default = { };
        description = "Systemd-specific options.";
      };
    };

    # libvirt's log and lock daemons, which the QEMU driver connects to.
    services.virtlogd = helperServiceOptions "libvirt logging daemon";
    services.virtlockd = helperServiceOptions "libvirt locking daemon";
    services.libvirt-guests = helperServiceOptions "libvirt guests suspend/resume service" // {
      environment = mkOption {
        type = types.attrsOf types.str;
        default = { };
        description = "Environment variables for the service.";
      };
      path = mkOption {
        type = types.listOf types.package;
        default = [ ];
        description = "Packages added to the service's PATH.";
      };
    };
  };

  config = mkIf cfg.enable {
    boot.kernelModules = mkIf cfg.enableKVM [
      "kvm"
      "kvm-intel"
      "kvm-amd"
    ];

    users.groups.libvirt.gid = mkDefault config.ids.gids.libvirt;

    environment.systemPackages = [
      cfg.package
      cfg.qemu.package
    ];

    # qemu-bridge-helper (which libvirt is built to run from
    # /run/wrappers/bin) reads its ACL from QEMU's sysconfdir, /etc.
    environment.etc."qemu/bridge.conf".text = concatMapStrings (br: ''
      allow ${br}
    '') cfg.allowedBridges;

    security.wrappers.qemu-bridge-helper = {
      setuid = true;
      owner = "root";
      group = "root";
      source = "${cfg.qemu.package}/libexec/qemu-bridge-helper";
    };

    services.libvirtd = {
      enable = true;
      # In the foreground: with --daemon the main process exits at once and
      # systemd treats the service as stopped.
      command = "${cfg.package}/bin/libvirtd";
      args = optionals (cfg.extraConfig != "") [
        "--config"
        "${pkgs.writeText "libvirtd.conf" cfg.extraConfig}"
      ];
      user = "root";
      restartPolicy = "on-failure";

      preStart = ''
        # Stable emulator/helper paths (not the GC-able store paths), which
        # the libvirt package searches and which end up in guest XML.
        mkdir -p /run/libvirt/nix-emulators /run/libvirt/nix-helpers
        for emulator in ${cfg.package}/libexec/libvirt_lxc ${cfg.qemu.package}/bin/qemu-kvm ${cfg.qemu.package}/bin/qemu-system-*; do
          ln -sfn "$emulator" /run/libvirt/nix-emulators/
        done
        ln -sfn ${cfg.qemu.package}/bin/qemu-pr-helper /run/libvirt/nix-helpers/qemu-pr-helper
      '';

      systemd = {
        after = [
          "network.target"
          "dbus.service"
          "virtlogd.service"
          "virtlockd.service"
        ];
        requires = [ "virtlogd.service" ];
        wants = [ "virtlockd.service" ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          Type = "notify";
          # Running guests are QEMU processes in this cgroup; keep them
          # alive when libvirtd restarts (as upstream's unit does).
          KillMode = "process";
          LimitNOFILE = "1024:524288";
          TasksMax = "32768";
          LimitMEMLOCK = "64M";
        };
      };
    };

    services.virtlogd = helperService "virtlogd";
    services.virtlockd = helperService "virtlockd";

    # Suspends/shuts down guests when the host stops and brings them back at
    # boot. The libvirt package patches the script to take these settings
    # from the environment.
    services.libvirt-guests = {
      enable = true;
      command = "${cfg.package}/libexec/libvirt-guests.sh";
      args = [ "start" ];
      user = "root";
      restartPolicy = "never";
      environment = {
        ON_BOOT = cfg.onBoot;
        ON_SHUTDOWN = cfg.onShutdown;
      };
      path = [
        cfg.package
        pkgs.gawk
      ];
      systemd = {
        after = [ "libvirtd.service" ];
        requires = [ "libvirtd.service" ];
        wantedBy = [ "multi-user.target" ];
        # A configuration switch must not suspend every running guest.
        restartIfChanged = false;
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStop = "${cfg.package}/libexec/libvirt-guests.sh stop";
          TimeoutStopSec = 0;
        };
      };
    };

    services.dbus.packages = [ cfg.package ];

    system.activationScripts.libvirtd = stringAfter [ "etc" "users" ] ''
      mkdir -p /var/lib/libvirt/qemu
      mkdir -p /var/log/libvirt
      mkdir -p /run/libvirt
    '';
  };
}
