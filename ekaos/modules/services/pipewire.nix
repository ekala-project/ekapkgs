# PipeWire — multimedia processing service
#
# Provides audio (and optionally video) routing via PipeWire,
# replacing PulseAudio and JACK with a unified modern stack.
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.pipewire;
  wpCfg = cfg.wireplumber;
  json = pkgs.formats.json { };

  # Plugin packages that config packages declare through passthru.
  requiredPackages = attr: ps: flatten (concatMap (p: attrByPath [ "passthru" attr ] [ ] p) ps);

  pluginsEnv =
    configPackages: lv2: ladspa:
    let
      lv2Plugins = pkgs.buildEnv {
        name = "pipewire-lv2-plugins";
        paths = lv2 ++ requiredPackages "requiredLv2Packages" configPackages;
        pathsToLink = [ "/lib/lv2" ];
      };
      ladspaPlugins = pkgs.buildEnv {
        name = "pipewire-ladspa-plugins";
        paths = ladspa ++ requiredPackages "requiredLadspaPackages" configPackages;
        pathsToLink = [ "/lib/ladspa" ];
      };
    in
    {
      LV2_PATH = "${lv2Plugins}/lib/lv2";
      LADSPA_PATH = "${ladspaPlugins}/lib/ladspa";
    };

  # Each extraConfig.<location>.<name> becomes
  # share/pipewire/<location>.conf.d/<name>.conf (JSON is valid SPA-JSON).
  pwExtraConfigPkg = pkgs.linkFarm "pipewire-extra-config" (
    concatMapAttrs (
      location: files:
      mapAttrs' (
        name: value:
        nameValuePair "share/pipewire/${location}.conf.d/${name}.conf" (json.generate "${name}.conf" value)
      ) files
    ) cfg.extraConfig
  );

  pwHasConfig =
    cfg.configPackages != [ ]
    || any (v: v != { }) (attrValues cfg.extraConfig)
    || (wpCfg.enable && wpCfg.configPackages != [ ]);

  pwConfigs = pkgs.buildEnv {
    name = "pipewire-configs";
    paths = cfg.configPackages ++ [ pwExtraConfigPkg ] ++ optionals wpCfg.enable wpCfg.configPackages;
    pathsToLink = [ "/share/pipewire" ];
  };

  pwPluginsEnv = pluginsEnv cfg.configPackages cfg.extraLv2Packages cfg.extraLadspaPackages;

  # A WirePlumber config file is a sequence of top-level sections, so each
  # section is rendered as `<section> = <json>`.
  wpExtraConfigPkg = pkgs.linkFarm "wireplumber-extra-config" (
    mapAttrs' (
      name: sections:
      nameValuePair "share/wireplumber/wireplumber.conf.d/${name}.conf" (
        pkgs.writeText "${name}.conf" (
          concatStringsSep "\n" (
            mapAttrsToList (section: content: "${section} = " + builtins.toJSON content) sections
          )
        )
      )
    ) wpCfg.extraConfig
  );

  wpExtraScriptsPkg = pkgs.linkFarm "wireplumber-extra-scripts" (
    mapAttrs' (
      path: text:
      nameValuePair "share/wireplumber/scripts/${path}" (pkgs.writeText (baseNameOf path) text)
    ) wpCfg.extraScripts
  );

  wpNoAudioConfigPkg = pkgs.writeTextDir "share/wireplumber/wireplumber.conf.d/90-ekaos-no-audio.conf" ''
    # PipeWire is not used for audio, so WirePlumber should not handle it
    wireplumber.profiles = {
      main = {
        hardware.audio = disabled
        hardware.bluetooth = disabled
      }
    }
  '';

  wpConfigPackages =
    wpCfg.configPackages
    ++ [
      wpExtraConfigPkg
      wpExtraScriptsPkg
    ]
    ++ optional (!cfg.audio.enable) wpNoAudioConfigPkg;

  wpConfigs = pkgs.buildEnv {
    name = "wireplumber-configs";
    paths = wpConfigPackages;
    pathsToLink = [ "/share/wireplumber" ];
  };

  wpEnv = pluginsEnv wpConfigPackages wpCfg.extraLv2Packages wpCfg.extraLadspaPackages // {
    # WirePlumber looks up configuration and scripts in XDG_DATA_DIRS; earlier
    # entries take precedence over the package's own files.
    XDG_DATA_DIRS = makeSearchPath "share" [
      wpConfigs
      wpCfg.package
    ];
  };

  confDropIns =
    location: example: description:
    mkOption {
      type = types.attrsOf json.type;
      default = { };
      inherit example;
      description = ''
        ${description}

        Every attribute becomes a drop-in file
        `/etc/pipewire/${location}.conf.d/<name>.conf`. See the
        `${location}.conf` documentation and the PipeWire wiki for the format.
      '';
    };
in

{
  options.services.pipewire = {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to enable the PipeWire multimedia service.";
    };

    description = mkOption {
      type = types.str;
      default = "PipeWire Multimedia Service";
      description = "Service description.";
    };

    command = mkOption {
      type = types.nullOr types.str;
      default = null;
      internal = true;
      description = "Command to run (set automatically for non-systemd service managers).";
    };

    args = mkOption {
      type = types.listOf types.str;
      internal = true;
      default = [ ];
      description = "Command arguments (set automatically).";
    };

    user = mkOption {
      type = types.str;
      default = "";
      description = "User to run PipeWire as (empty for user service).";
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

    package = mkOption {
      type = types.package;
      default = pkgs.pipewire;
      description = "PipeWire package to use.";
    };

    audio.enable = mkOption {
      type = types.bool;
      default = true;
      description = "Whether to use PipeWire as the primary audio server.";
    };

    alsa = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Whether to enable ALSA compatibility.";
      };

      support32Bit = mkOption {
        type = types.bool;
        default = false;
        description = "Whether to enable 32-bit ALSA compatibility on 64-bit systems.";
      };
    };

    extraConfig = {
      pipewire = confDropIns "pipewire" {
        "10-clock-rate"."context.properties"."default.clock.rate" = 44100;
      } "Additional configuration for the PipeWire server.";

      client = confDropIns "client" {
        "10-no-resample"."stream.properties"."resample.disable" = true;
      } "Additional configuration for the PipeWire client library, used by most applications.";

      jack = confDropIns "jack" {
        "20-hide-midi"."jack.properties"."jack.show-midi" = false;
      } "Additional configuration for the PipeWire JACK server and client library.";

      pipewire-pulse = confDropIns "pipewire-pulse" {
        "15-force-s16-info"."pulse.rules" = [
          {
            matches = [ { "application.process.binary" = "my-broken-app"; } ];
            actions.quirks = [ "force-s16-info" ];
          }
        ];
      } "Additional configuration for the PipeWire PulseAudio server.";
    };

    configPackages = mkOption {
      type = types.listOf types.package;
      default = [ ];
      example = literalExpression ''
        [
          (pkgs.writeTextDir "share/pipewire/pipewire.conf.d/10-loopback.conf" '''
            context.modules = [ { name = libpipewire-module-loopback, args = { } } ]
          ''')
        ]
      '';
      description = ''
        Packages providing PipeWire configuration as `share/pipewire/*/*.conf`
        files. They are linked into `/etc/pipewire`.

        LV2/LADSPA plugins that a config package needs are added automatically
        from its `passthru.requiredLv2Packages` and
        `passthru.requiredLadspaPackages`.
      '';
    };

    extraLv2Packages = mkOption {
      type = types.listOf types.package;
      default = [ ];
      example = literalExpression "[ pkgs.lsp-plugins ]";
      description = ''
        Packages providing LV2 plugins in `lib/lv2` to make available to
        PipeWire (e.g. for filter chains) through `LV2_PATH`.
      '';
    };

    extraLadspaPackages = mkOption {
      type = types.listOf types.package;
      default = [ ];
      example = literalExpression "[ pkgs.noisetorch-ladspa ]";
      description = ''
        Packages providing LADSPA plugins in `lib/ladspa` to make available to
        PipeWire (e.g. for filter chains) through `LADSPA_PATH`.
      '';
    };

    pulse.enable = mkOption {
      type = types.bool;
      default = true;
      description = "Whether to enable PulseAudio compatibility.";
    };

    jack.enable = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to enable JACK compatibility.";
    };

    wireplumber = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "Whether to enable WirePlumber as the session manager.";
      };

      package = mkOption {
        type = types.package;
        default = pkgs.wireplumber;
        description = "WirePlumber package to use.";
      };

      extraConfig = mkOption {
        # Two levels: a WirePlumber config file is a sequence of top-level
        # sections rather than a single JSON object.
        type = types.attrsOf (types.attrsOf json.type);
        default = { };
        example = literalExpression ''
          {
            "log-level-debug"."context.properties"."log.level" = "D";
            "wh-1000xm3-ldac-hq"."monitor.bluez.rules" = [
              {
                matches = [ { "device.name" = "~bluez_card.*"; "device.product.id" = "0x0cd3"; } ];
                actions.update-props."bluez5.a2dp.ldac.quality" = "hq";
              }
            ];
          }
        '';
        description = ''
          Additional WirePlumber configuration. Every attribute becomes a
          drop-in `wireplumber.conf.d/<name>.conf`, whose value maps section
          names (e.g. `"monitor.bluez.rules"`) to their contents.
        '';
      };

      extraScripts = mkOption {
        type = types.attrsOf types.lines;
        default = { };
        example = {
          "test/hello-world.lua" = ''
            print("Hello, world!")
          '';
        };
        description = ''
          Additional Lua scripts for WirePlumber, keyed by their path relative
          to the `scripts` directory. A script only runs when a component that
          references it is required by an active profile (see `extraConfig`).
        '';
      };

      configPackages = mkOption {
        type = types.listOf types.package;
        default = [ ];
        example = literalExpression ''
          [
            (pkgs.writeTextDir "share/wireplumber/wireplumber.conf.d/10-bluez.conf" '''
              monitor.bluez.properties = { bluez5.roles = [ a2dp_sink a2dp_source ] }
            ''')
          ]
        '';
        description = ''
          Packages providing WirePlumber configuration and scripts under
          `share/wireplumber`. Their `share/pipewire` files are added to
          PipeWire's configuration as well.
        '';
      };

      extraLv2Packages = mkOption {
        type = types.listOf types.package;
        default = [ ];
        description = "Packages providing LV2 plugins in `lib/lv2` to make available to WirePlumber.";
      };

      extraLadspaPackages = mkOption {
        type = types.listOf types.package;
        default = [ ];
        description = "Packages providing LADSPA plugins in `lib/ladspa` to make available to WirePlumber.";
      };
    };
  };

  config = mkIf cfg.enable {
    # Only emit the cross-platform system command for runit; systemd runs
    # PipeWire via systemd.user.services.pipewire below.
    services.pipewire = mkIf (config.serviceManager.runit.enable or false) {
      command = "${cfg.package}/bin/pipewire";
      args = [ ];
      restartPolicy = "on-failure";
    };

    environment.systemPackages = [
      cfg.package
    ]
    ++ lib.optional cfg.wireplumber.enable cfg.wireplumber.package;

    # PipeWire reads drop-ins from /etc/pipewire/<file>.conf.d on top of the
    # package's own share/pipewire.
    environment.etc.pipewire = mkIf pwHasConfig {
      source = "${pwConfigs}/share/pipewire";
    };

    # PipeWire systemd user service
    systemd.user.services.pipewire = {
      description = cfg.description;
      environment = pwPluginsEnv;
      after = [ "graphical-session.target" ];
      wantedBy = [ "default.target" ];
      serviceConfig = {
        ExecStart = "${cfg.package}/bin/pipewire";
        Restart = cfg.restartPolicy;
        RestartSec = 5;
        Type = "simple";
        Slice = "session.slice";
      };
    };

    # PipeWire socket activation
    systemd.user.sockets.pipewire = {
      description = "PipeWire Multimedia System Socket";
      wantedBy = [ "sockets.target" ];
      listenStreams = [ "%t/pipewire-0" ];
      socketConfig = {
        SocketMode = "0600";
      };
    };

    # PulseAudio compatibility service
    systemd.user.services.pipewire-pulse = mkIf cfg.pulse.enable {
      description = "PipeWire PulseAudio Compatibility";
      environment = pwPluginsEnv;
      after = [ "pipewire.service" ];
      bindsTo = [ "pipewire.service" ];
      wantedBy = [ "pipewire.service" ];
      serviceConfig = {
        ExecStart = "${cfg.package}/bin/pipewire-pulse";
        Restart = cfg.restartPolicy;
        RestartSec = 5;
        Type = "simple";
        Slice = "session.slice";
      };
    };

    systemd.user.sockets.pipewire-pulse = mkIf cfg.pulse.enable {
      description = "PipeWire PulseAudio Socket";
      wantedBy = [ "sockets.target" ];
      listenStreams = [ "%t/pulse/native" ];
      socketConfig = {
        SocketMode = "0600";
      };
    };

    # WirePlumber session manager
    systemd.user.services.wireplumber = mkIf cfg.wireplumber.enable {
      description = "WirePlumber Session Manager";
      environment = wpEnv;
      after = [ "pipewire.service" ];
      bindsTo = [ "pipewire.service" ];
      wantedBy = [ "pipewire.service" ];
      serviceConfig = {
        ExecStart = "${cfg.wireplumber.package}/bin/wireplumber";
        Restart = cfg.restartPolicy;
        RestartSec = 5;
        Type = "simple";
        Slice = "session.slice";
      };
    };

    # Session variables for audio routing
    environment.sessionVariables = mkIf cfg.audio.enable {
      SDL_AUDIODRIVER = "pipewire";
    };
  };
}
