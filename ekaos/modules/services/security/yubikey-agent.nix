# yubikey-agent — seamless ssh-agent for YubiKeys (per-user service)
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.yubikey-agent;
in
{
  ###### interface

  options = {

    services.yubikey-agent = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Whether to start yubikey-agent when you log in.  Also sets
          SSH_AUTH_SOCK to point at yubikey-agent.

          Note that yubikey-agent needs a pinentry program on its PATH;
          see {option}`services.yubikey-agent.pinentryPackage`.
        '';
      };

      package = lib.mkPackageOption pkgs "yubikey-agent" { };

      # NixOS reads this from programs.gnupg.agent.pinentryPackage, which
      # EkaOS does not have at the system level.
      pinentryPackage = lib.mkOption {
        type = lib.types.nullOr lib.types.package;
        default = null;
        example = lib.literalExpression "pkgs.pinentry-bemenu";
        description = ''
          Pinentry package placed on the PATH of the yubikey-agent user service.
          When null, the user unit shipped by the package is used unchanged.
        '';
      };
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
    systemd.packages = [ cfg.package ];

    # The packaged user unit is enabled for every user session.
    systemd.install.user."yubikey-agent.service".wantedBy = lib.mkIf (cfg.pinentryPackage == null) [
      "default.target"
    ];

    # EkaOS generated units replace the packaged unit entirely (NixOS uses a
    # drop-in), so the packaged unit is reproduced with pinentry on PATH.
    systemd.user.services.yubikey-agent = lib.mkIf (cfg.pinentryPackage != null) {
      description = "Seamless ssh-agent for YubiKeys";
      documentation = [ "https://filippo.io/yubikey-agent" ];
      path = [ cfg.pinentryPackage ];
      wantedBy = [ "default.target" ];
      serviceConfig = {
        ExecStart = "${cfg.package}/bin/yubikey-agent -l %t/yubikey-agent/yubikey-agent.sock";
        ExecReload = "${pkgs.coreutils}/bin/kill -HUP $MAINPID";
        IPAddressDeny = "any";
        RestrictAddressFamilies = "AF_UNIX";
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        LockPersonality = true;
        SystemCallFilter = [
          "@system-service"
          "~@privileged @resources"
        ];
        SystemCallErrorNumber = "EPERM";
        SystemCallArchitectures = "native";
        NoNewPrivileges = true;
        KeyringMode = "private";
        UMask = "0177";
        RuntimeDirectory = "yubikey-agent";
      };
    };

    # Yubikey-agent expects pcsd to be running in order to function.
    # TODO(ekaos): services.pcscd does not exist yet; enable it here once ported.

    # NixOS sets this in environment.extraInit (only when SSH_AUTH_SOCK is
    # unset); EkaOS has no extraInit, so set it for user sessions instead.
    environment.sessionVariables.SSH_AUTH_SOCK = "\${XDG_RUNTIME_DIR}/yubikey-agent/yubikey-agent.sock";
  };
}
