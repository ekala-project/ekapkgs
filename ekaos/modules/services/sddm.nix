# SDDM — Simple Desktop Display Manager
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.sddm;
in

{
  options.services.sddm = {
    enable = mkEnableOption "SDDM, the Simple Desktop Display Manager";

    package = mkOption {
      type = types.package;
      default = pkgs.sddm;
      description = "SDDM package to use.";
    };

    wayland.enable = mkOption {
      type = types.bool;
      default = true;
      description = "Whether to run SDDM under Wayland.";
    };

    theme = mkOption {
      type = types.str;
      default = "";
      description = "Theme to use for the SDDM login screen.";
    };

    autoNumlock = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to enable Num Lock at login.";
    };

    extraConfig = mkOption {
      type = types.lines;
      default = "";
      description = "Extra SDDM configuration appended to sddm.conf.";
    };

    settings = mkOption {
      type = types.attrsOf (types.attrsOf types.anything);
      default = { };
      description = ''
        SDDM configuration as a nested attribute set.
        Keys are INI sections, values are key-value pairs.
      '';
    };
  };

  config = mkMerge [
    {
      # corepkgs' ids table has no sddm entry; extend it with NixOS's id.
      ids.uids.sddm = 223;
      ids.gids.sddm = 223;
    }

    (mkIf cfg.enable {
      environment.systemPackages = [ cfg.package ];

      # The daemon runs the greeter as the hardcoded user "sddm" and keeps
      # state.conf in that user's home directory, so it must exist and be
      # writable by it.
      users.users.sddm = {
        isSystemUser = true;
        uid = mkDefault config.ids.uids.sddm;
        group = "sddm";
        homeDirectory = "/var/lib/sddm";
        createHome = true;
        description = "SDDM greeter user";
      };
      users.groups.sddm.gid = mkDefault config.ids.gids.sddm;

      # Provide the wayland-sessions directory for session discovery
      environment.pathsToLink = [
        "/share/wayland-sessions"
        "/share/xsessions"
      ];

      # SDDM systemd service
      systemd.services.sddm = {
        description = "SDDM Display Manager";
        after = [
          "systemd-user-sessions.service"
          "getty@tty1.service"
          "plymouth-quit.service"
        ];
        conflicts = [ "getty@tty1.service" ];
        wantedBy = [ "graphical.target" ];

        serviceConfig = {
          ExecStart = "${cfg.package}/bin/sddm";
          Restart = "always";
        };

        environment = mkMerge [
          (mkIf (cfg.theme != "") { SDDM_THEME = cfg.theme; })
        ];
      };

      # Graphical target as default
      systemd.defaultUnit = mkDefault "graphical.target";

      # PAM services for SDDM
      #
      # `sddm` is the interactive login prompt and keeps the default stack, so
      # it picks up u2f/fprintd when those are enabled globally.
      security.pam.services.sddm = { };

      # The greeter runs as the sddm user and never authenticates anyone; it
      # must not prompt for a security key or fingerprint.
      security.pam.services.sddm-greeter = {
        u2fAuth = mkDefault false;
        fprintAuth = mkDefault false;
        text = mkDefault ''
          # PAM configuration for sddm-greeter
          auth      required    pam_succeed_if.so audit quiet_success user = sddm
          auth      optional    pam_permit.so

          account   required    pam_succeed_if.so audit quiet_success user = sddm
          account   sufficient  pam_unix.so

          password  required    pam_deny.so

          session   required    pam_succeed_if.so audit quiet_success user = sddm
          session   required    pam_env.so
          session   optional    pam_systemd.so
          session   optional    pam_keyinit.so force revoke
          session   optional    pam_permit.so
        '';
      };

      # Autologin skips authentication entirely (for regular users only); the
      # remaining stacks are shared with the interactive sddm service.
      security.pam.services.sddm-autologin = {
        u2fAuth = mkDefault false;
        fprintAuth = mkDefault false;
        text = mkDefault ''
          # PAM configuration for sddm-autologin
          auth      requisite   pam_nologin.so
          auth      required    pam_succeed_if.so uid >= 1000 quiet
          auth      required    pam_permit.so

          account   include     sddm

          password  include     sddm

          session   include     sddm
        '';
      };
    })
  ];
}
