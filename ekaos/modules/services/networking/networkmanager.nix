# NetworkManager service module
# Provides automatic network configuration via NetworkManager
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.networking.networkmanager;

  ini = pkgs.formats.ini { };
  toml = pkgs.formats.toml { };

  concatPluginAttrs = attr: concatMap (plugin: plugin.${attr} or [ ]) cfg.plugins;
  pluginRuntimeDeps = concatPluginAttrs "networkManagerRuntimeDeps";
  pluginDbusDeps = concatPluginAttrs "networkManagerDbusDeps";

  packages = [ cfg.package ] ++ cfg.plugins ++ pluginRuntimeDeps;

  # Declarative profiles are rendered to the store with $VARIABLE
  # placeholders, which are substituted from environmentFiles at runtime
  # into the in-memory /run/NetworkManager/system-connections.
  profileFiles = mapAttrs (name: profile: ini.generate "${name}.nmconnection" profile) (
    cfg.ensureProfiles.profiles
  );

  ensureProfilesScript = ''
    umask 0177
    mkdir -p /run/NetworkManager/system-connections
  ''
  + concatStrings (
    mapAttrsToList (name: file: ''
      ${pkgs.gettext}/bin/envsubst < ${file} > ${escapeShellArg "/run/NetworkManager/system-connections/${name}.nmconnection"}
    '') profileFiles
  )
  + ''
    ${cfg.package}/bin/nmcli connection reload
  '';

  secretEntries = cfg.ensureProfiles.secrets.entries;

  secretAgentConfig = toml.generate "nm-file-secret-agent.toml" {
    entry = map (
      e:
      {
        inherit (e) key file;
      }
      // optionalAttrs (e.matchId != null) { match_id = e.matchId; }
      // optionalAttrs (e.matchUuid != null) { match_uuid = e.matchUuid; }
      // optionalAttrs (e.matchType != null) { match_type = e.matchType; }
      // optionalAttrs (e.matchIface != null) { match_iface = e.matchIface; }
      // optionalAttrs (e.matchSetting != null) { match_setting = e.matchSetting; }
      // optionalAttrs (e.trim != null) { inherit (e) trim; }
    ) secretEntries;
  };

  # Generate NetworkManager.conf
  nmConf = pkgs.writeText "NetworkManager.conf" ''
    [main]
    plugins=keyfile
    ${optionalString (cfg.dns != "default") "dns=${cfg.dns}"}
    ${optionalString (cfg.unmanaged != [ ]) ''

      [keyfile]
      unmanaged-devices=${concatStringsSep ";" (map (d: "interface-name:${d}") cfg.unmanaged)}
    ''}

    ${optionalString cfg.wifi.enable ''
      [device]
      wifi.scan-rand-mac-address=${if cfg.wifi.macRandomization then "yes" else "no"}
    ''}

    ${cfg.extraConfig}
  '';

in

{
  options = {
    networking.networkmanager = {
      enable = mkOption {
        type = types.bool;
        default = false;
        description = ''
          Whether to enable NetworkManager for automatic network configuration.

          NetworkManager manages network connections via D-Bus and provides
          a unified interface for Ethernet, WiFi, and mobile broadband.
        '';
      };

      package = mkOption {
        type = types.package;
        default = pkgs.networkmanager or (throw "networkmanager package not available in ekapkgs");
        defaultText = literalExpression "pkgs.networkmanager";
        description = "The NetworkManager package to use.";
      };

      dns = mkOption {
        type = types.enum [
          "default"
          "none"
          "systemd-resolved"
          "dnsmasq"
        ];
        default = "default";
        description = ''
          DNS resolution backend for NetworkManager.

          - default: NetworkManager manages /etc/resolv.conf directly
          - none: NetworkManager does not touch DNS
          - systemd-resolved: Use systemd-resolved
          - dnsmasq: Use dnsmasq as local resolver
        '';
      };

      unmanaged = mkOption {
        type = types.listOf types.str;
        default = [ ];
        example = [
          "lo"
          "docker0"
          "br-*"
        ];
        description = ''
          List of interface names (or patterns) that NetworkManager should not manage.
        '';
      };

      wifi = {
        enable = mkOption {
          type = types.bool;
          default = true;
          description = "Whether to enable WiFi support in NetworkManager.";
        };

        macRandomization = mkOption {
          type = types.bool;
          default = true;
          description = "Whether to randomize MAC address during WiFi scanning.";
        };

        backend = mkOption {
          type = types.enum [
            "wpa_supplicant"
            "iwd"
          ];
          default = "wpa_supplicant";
          description = "WiFi backend to use.";
        };
      };

      extraConfig = mkOption {
        type = types.lines;
        default = "";
        description = "Additional lines appended to NetworkManager.conf.";
      };

      plugins = mkOption {
        type =
          let
            networkManagerPluginPackage = types.package // {
              description = "NetworkManager plugin package";
              check =
                p:
                assertMsg (types.package.check p && p ? networkManagerPlugin && isString p.networkManagerPlugin) ''
                  Package ‘${p.name}’ is not a NetworkManager plugin.
                  Those need to have a ‘networkManagerPlugin’ attribute.
                '';
            };
          in
          types.listOf networkManagerPluginPackage;
        default = [ ];
        example = literalExpression "[ pkgs.networkmanager-openvpn ]";
        description = ''
          NetworkManager VPN plugin packages to install.

          Each plugin's service description is linked into
          `/etc/NetworkManager/VPN`, and the plugin, its D-Bus policy and
          its runtime dependencies are installed.
        '';
      };

      ensureProfiles = {
        profiles = mkOption {
          type = types.attrsOf (
            types.submodule {
              freeformType = ini.type;
              options.connection = {
                id = mkOption {
                  type = types.str;
                  description = "Name displayed by NetworkManager and GUIs.";
                };
                type = mkOption {
                  type = types.str;
                  example = "wifi";
                  description = "Connection type, like vpn, wireguard, gsm or wifi.";
                };
              };
            }
          );
          apply = filterAttrsRecursive (_: v: v != { });
          default = { };
          example = literalExpression ''
            {
              home-wifi = {
                connection = {
                  id = "home-wifi";
                  type = "wifi";
                };
                wifi = {
                  mode = "infrastructure";
                  ssid = "Home Wi-Fi";
                };
                wifi-security = {
                  key-mgmt = "wpa-psk";
                  psk = "$HOME_WIFI_PASSWORD";
                };
                ipv4.method = "auto";
                ipv6.method = "auto";
              };
            }
          '';
          description = ''
            Declarative NetworkManager connection profiles, in the
            [keyfile format](https://networkmanager.dev/docs/api/latest/nm-settings-keyfile.html).

            After NetworkManager starts, the `NetworkManager-ensure-profiles`
            unit writes the profiles to `/run/NetworkManager/system-connections`.
            `$VARIABLE` references are substituted (with envsubst) from
            {option}`environmentFiles`, so secrets can stay out of the Nix store.

            A profile edited through NetworkManager is moved to persistent
            storage and becomes an ad-hoc profile. A profile removed from the
            configuration disappears at the next reboot, when NetworkManager's
            runtime directory is cleared.
          '';
        };

        environmentFiles = mkOption {
          type = types.listOf types.path;
          default = [ ];
          example = [ "/run/secrets/network-manager.env" ];
          description = ''
            Environment files whose variables are substituted into
            {option}`profiles`.
          '';
        };

        secrets = {
          package = mkOption {
            type = types.package;
            default = pkgs.nm-file-secret-agent;
            defaultText = literalExpression "pkgs.nm-file-secret-agent";
            description = "The nm-file-secret-agent package to use.";
          };

          entries = mkOption {
            default = [ ];
            example = literalExpression ''
              [
                {
                  matchId = "My WireGuard VPN";
                  matchType = "wireguard";
                  matchSetting = "wireguard";
                  key = "private-key";
                  file = "/root/wireguard_key";
                }
              ]
            '';
            description = ''
              Secrets that nm-file-secret-agent gives NetworkManager by
              reading them from files. The agent only answers profiles that
              ask an agent for their secrets (for example
              `wifi-security.psk-flags = 1`).
            '';
            type = types.listOf (
              types.submodule {
                options = {
                  matchId = mkOption {
                    type = types.nullOr types.str;
                    default = null;
                    description = "Connection id (`connection.id`) to match.";
                  };
                  matchUuid = mkOption {
                    type = types.nullOr types.str;
                    default = null;
                    description = "Connection UUID to match.";
                  };
                  matchType = mkOption {
                    type = types.nullOr types.str;
                    default = null;
                    description = "Connection type to match.";
                  };
                  matchIface = mkOption {
                    type = types.nullOr types.str;
                    default = null;
                    description = "Interface name to match.";
                  };
                  matchSetting = mkOption {
                    type = types.nullOr types.str;
                    default = null;
                    description = "Setting section the secret is requested for.";
                  };
                  key = mkOption {
                    type = types.str;
                    description = "Key in the setting section that this entry provides.";
                  };
                  file = mkOption {
                    type = types.str;
                    description = "File the secret is read from.";
                  };
                  trim = mkOption {
                    type = types.nullOr types.bool;
                    default = true;
                    description = "Whether to strip surrounding whitespace from the file's contents.";
                  };
                };
              }
            );
          };
        };
      };
    };

    # Service interface options for the cross-platform service manager
    services.network-manager = {
      enable = mkOption {
        type = types.bool;
        default = false;
        description = "Whether to enable the NetworkManager service.";
      };

      description = mkOption {
        type = types.str;
        default = "NetworkManager";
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
        default = "always";
        description = "Restart policy.";
      };

      path = mkOption {
        type = types.listOf types.package;
        internal = true;
        default = [ ];
        description = "Packages added to the service's PATH (set automatically).";
      };

      systemd = mkOption {
        type = types.attrsOf types.anything;
        default = { };
        description = "Systemd-specific options.";
      };
    };

    services.nm-file-secret-agent = {
      enable = mkOption {
        type = types.bool;
        default = false;
        internal = true;
        description = ''
          Whether to run nm-file-secret-agent (set automatically when
          {option}`networking.networkmanager.ensureProfiles.secrets.entries`
          is non-empty).
        '';
      };

      description = mkOption {
        type = types.str;
        default = "NetworkManager secret agent that responds with the content of preconfigured files";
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
        default = "always";
        description = "Restart policy.";
      };

      systemd = mkOption {
        type = types.attrsOf types.anything;
        default = { };
        description = "Systemd-specific options.";
      };
    };
  };

  config = mkIf cfg.enable {
    # NetworkManager service
    services.network-manager = {
      enable = true;
      command = "${cfg.package}/bin/NetworkManager";
      args = [
        "--no-daemon"
        "--config=${nmConf}"
      ];
      user = "root";
      restartPolicy = "always";
      # Plugins look up their helpers (openvpn, pppd, ...) in PATH
      path = pluginRuntimeDeps;
      systemd = {
        after = [
          "dbus.service"
          "network-pre.target"
        ];
        wantedBy = [ "multi-user.target" ];
      };
    };

    # One-shot helper (internal plumbing): write the declarative profiles
    # once NetworkManager is up
    systemd.services.NetworkManager-ensure-profiles = mkIf (cfg.ensureProfiles.profiles != { }) {
      description = "Ensure that NetworkManager declarative profiles are created";
      wantedBy = [ "multi-user.target" ];
      before = [ "network-online.target" ];
      after = [ "network-manager.service" ];
      requires = [ "network-manager.service" ];
      script = ensureProfilesScript;
      restartTriggers = attrValues profileFiles;
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        EnvironmentFile = cfg.ensureProfiles.environmentFiles;
        UMask = "0177";
      };
    };

    services.nm-file-secret-agent = mkIf (secretEntries != [ ]) {
      enable = true;
      command = getExe cfg.ensureProfiles.secrets.package;
      args = [
        "--conf"
        "${secretAgentConfig}"
      ];
      systemd = {
        requires = [ "network-manager.service" ];
        after = [ "network-manager.service" ];
        wantedBy = [ "multi-user.target" ];
        restartTriggers = [ secretAgentConfig ];
      };
    };

    # D-Bus is required for NetworkManager
    services.dbus.packages = packages ++ pluginDbusDeps;

    # Install NetworkManager config, VPN plugin descriptions and utilities
    environment.etc = {
      "NetworkManager/NetworkManager.conf".source = nmConf;
    }
    // listToAttrs (
      map (
        pkg:
        nameValuePair "NetworkManager/${pkg.networkManagerPlugin}" {
          source = "${pkg}/lib/NetworkManager/${pkg.networkManagerPlugin}";
        }
      ) cfg.plugins
    );
    environment.systemPackages = packages;

    users.groups.networkmanager.gid = mkDefault config.ids.gids.networkmanager;
    users.groups.nm-openvpn.gid = mkDefault config.ids.gids.nm-openvpn;
    # networkmanager-openvpn drops openvpn's privileges to this user
    users.users.nm-openvpn = {
      isSystemUser = true;
      uid = mkDefault config.ids.uids.nm-openvpn;
      group = "nm-openvpn";
      extraGroups = [ "networkmanager" ];
      description = "NetworkManager OpenVPN user";
    };

    # Ensure NetworkManager does not conflict with manual networking
    networking.useDHCP = mkDefault false;

    # Add nm-online dispatcher to wait for network
    system.activationScripts.networkmanager = stringAfter [ "etc" "users" ] ''
      mkdir -p /etc/NetworkManager/system-connections
      mkdir -p /var/lib/NetworkManager
      chmod 700 /etc/NetworkManager/system-connections
    '';
  };
}
