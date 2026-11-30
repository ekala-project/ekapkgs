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

  systemctl = "${config.systemd.package}/bin/systemctl";

  # INI values: lists become comma-separated, as SDDM expects for
  # QStringList entries such as SessionDir and HideShells.
  mkValueString =
    v:
    if isList v then
      concatMapStringsSep "," (generators.mkValueStringDefault { }) v
    else
      generators.mkValueStringDefault { } v;

  defaultSettings = {
    General = {
      HaltCommand = "${systemctl} poweroff";
      RebootCommand = "${systemctl} reboot";
      Numlock = if cfg.autoNumlock then "on" else "none";
      DisplayServer = if cfg.wayland.enable then "wayland" else "x11";
    };

    Theme = {
      ThemeDir = "/run/current-system/sw/share/sddm/themes";
      FacesDir = "/run/current-system/sw/share/sddm/faces";
    }
    // optionalAttrs (cfg.theme != "") { Current = cfg.theme; };

    Users = {
      DefaultPath = "/run/current-system/sw/bin";
      HideShells = "/run/current-system/sw/bin/nologin";
    };

    Wayland = {
      SessionDir = "/run/current-system/sw/share/wayland-sessions";
    }
    // optionalAttrs cfg.wayland.enable { CompositorCommand = cfg.wayland.compositorCommand; };

    X11 = {
      SessionDir = "/run/current-system/sw/share/xsessions";
    }
    // optionalAttrs (!cfg.wayland.enable) { ServerPath = "${pkgs.xorg-server}/bin/X"; };
  }
  // optionalAttrs (cfg.autoLogin.user != null) {
    Autologin = {
      User = cfg.autoLogin.user;
      Relogin = cfg.autoLogin.relogin;
    }
    // optionalAttrs (cfg.autoLogin.session != null) { Session = cfg.autoLogin.session; };
  };

  configText =
    generators.toINI { mkKeyValue = generators.mkKeyValueDefault { inherit mkValueString; } "="; } (
      recursiveUpdate defaultSettings cfg.settings
    )
    + optionalString (cfg.extraConfig != "") ("\n" + cfg.extraConfig);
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
      description = "Whether to run the SDDM greeter under Wayland (General.DisplayServer).";
    };

    wayland.compositorCommand = mkOption {
      type = types.str;
      default = "${pkgs.weston}/bin/weston --shell=kiosk";
      defaultText = literalExpression ''"''${pkgs.weston}/bin/weston --shell=kiosk"'';
      description = "Wayland compositor that hosts the greeter (Wayland.CompositorCommand).";
    };

    autoLogin = {
      user = mkOption {
        type = types.nullOr types.str;
        default = null;
        example = "alice";
        description = ''
          User to log in automatically at boot, through the sddm-autologin
          PAM service. Must have a uid of at least 1000.
        '';
      };

      session = mkOption {
        type = types.nullOr types.str;
        default = null;
        example = "hyprland.desktop";
        description = ''
          Session file used for autologin, looked up in the wayland-sessions
          and xsessions directories. If null, SDDM uses the last session.
        '';
      };

      relogin = mkOption {
        type = types.bool;
        default = false;
        description = "Whether to log the user back in when the session exits.";
      };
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
      description = "Extra SDDM configuration appended verbatim to /etc/sddm.conf.";
    };

    settings = mkOption {
      type = types.attrsOf (types.attrsOf types.anything);
      default = { };
      description = ''
        SDDM configuration as a nested attribute set, rendered to
        /etc/sddm.conf. Keys are INI sections, values are key-value pairs;
        lists are joined with commas. Merged over the module's defaults.
      '';
      example = {
        Autologin = {
          User = "alice";
          Session = "hyprland.desktop";
        };
      };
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

      # SDDM reads /etc/sddm.conf, then /etc/sddm.conf.d/*.conf.
      environment.etc."sddm.conf".text = configText;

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
        "/share/sddm"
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

        restartTriggers = [ configText ];

        serviceConfig = {
          ExecStart = "${cfg.package}/bin/sddm";
          Restart = "always";
        };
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
