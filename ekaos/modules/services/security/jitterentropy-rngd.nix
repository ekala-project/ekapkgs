# jitterentropy-rngd — CPU jitter based entropy gatherer daemon
{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.services.jitterentropy-rngd;
in
{
  options.services.jitterentropy-rngd = {
    enable = lib.mkEnableOption "jitterentropy-rngd service configuration";
    package = lib.mkPackageOption pkgs "jitterentropy-rngd" { };
    osr = lib.mkOption {
      type = lib.types.ints.between 3 20;
      default = 3;
      description = "Oversampling rate for jitterentropy (3 to 20)";
    };
    flags = lib.mkOption {
      type = lib.types.int;
      default = 0;
      description = "Additional flags to pass to jitterentropy";
    };
    forceSP800-90B = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Force SP800-90B mode for entropy reading";
    };
    memlockLimit = lib.mkOption {
      type = lib.types.str;
      default = "2M";
      description = "Set limit for lockable memory with mlock";
    };
    verbose = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Enable verbose log messages";
    };
  };

  config =
    let
      # use identical arguments for status and service execution,
      # in order to get meaningful output
      args =
        "--osr ${toString cfg.osr} --flags ${toString cfg.flags}"
        + lib.optionalString cfg.forceSP800-90B " --sp800-90b"
        + lib.optionalString cfg.verbose " -vvv";
    in
    lib.mkIf cfg.enable {
      # EkaOS generates complete units that shadow packaged ones (NixOS
      # writes a drop-in here), so the packaged unit is reproduced in full.
      systemd.services.jitterentropy = {
        description = "Jitterentropy Gatherer Daemon";
        wantedBy = [ "basic.target" ];
        after = [ "local-fs.target" ];
        before = [ "sysinit.target" ];
        unitConfig.DefaultDependencies = false;
        serviceConfig = {
          # logs used configuration for comparison
          ExecStartPre = [ "-${cfg.package}/bin/jitterentropy-rngd --status ${args}" ];
          ExecStart = "${cfg.package}/bin/jitterentropy-rngd ${args}";
          LimitMEMLOCK = cfg.memlockLimit;
          CapabilityBoundingSet = "CAP_SYS_ADMIN";
          DeviceAllow = [
            "/dev/null rw"
            "/dev/random rw"
          ];
          DevicePolicy = "strict";
          IPAddressDeny = "any";
          LockPersonality = true;
          MemoryDenyWriteExecute = true;
          MountFlags = "private";
          NoNewPrivileges = true;
          PrivateDevices = true;
          PrivateMounts = true;
          PrivateNetwork = true;
          PrivateTmp = true;
          PrivateUsers = false;
          ProtectControlGroups = true;
          ProtectHome = true;
          ProtectKernelModules = true;
          ProtectKernelTunables = true;
          ProtectSystem = "strict";
          ReadOnlyPaths = "-/";
          RemoveIPC = true;
          RestrictAddressFamilies = "none";
          RestrictNamespaces = true;
          RestrictRealtime = true;
          SystemCallArchitectures = "native";
          SystemCallFilter = [
            "@system-service"
            "~@chown @clock @cpu-emulation @debug @ipc @module @mount @obsolete @privileged @raw-io @reboot @resources @swap memfd_create mincore mlockall personality"
          ];
          UMask = "0077";
        };
      };
    };
}
