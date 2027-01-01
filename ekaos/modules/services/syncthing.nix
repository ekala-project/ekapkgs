# Syncthing — continuous file synchronization
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.syncthing;

  jsonFormat = pkgs.formats.json { };

  guiPort = toInt (last (splitString ":" cfg.guiAddress));

  # REST API representation of the declarative settings
  devices = mapAttrsToList (
    _: d:
    removeAttrs d [ "id" ]
    // {
      deviceID = d.id;
    }
  ) cfg.settings.devices;

  folders = mapAttrsToList (
    _: f:
    removeAttrs f [ "enable" ]
    // {
      devices = map (name: { deviceID = cfg.settings.devices.${name}.id; }) f.devices;
    }
  ) (filterAttrs (_: f: f.enable) cfg.settings.folders);

  hasSettings =
    cfg.settings.devices != { }
    || cfg.settings.folders != { }
    || cfg.settings.options != { }
    || cfg.settings.gui != { };

  jq = "${pkgs.jq}/bin/jq";

  jsonFile = name: value: pkgs.writeText "syncthing-${name}.json" (builtins.toJSON value);

  # Push `items` to /rest/config/<kind> one object at a time (POST adds or
  # replaces), then, when overriding, delete entries that are not declared.
  # The local device is never deleted.
  syncItems =
    kind: idKey: items: override:
    let
      file = jsonFile kind items;
    in
    ''
      ${jq} -c '.[]' ${file} | while read -r item; do
        curl -X POST -d "$item" "$base/config/${kind}" >/dev/null
      done
    ''
    + optionalString override ''
      curl "$base/config/${kind}" |
        ${jq} -r --slurpfile new ${file} --arg me "$myID" \
          '.[].${idKey} | select(. != $me and (. as $id | $new[0] | map(.${idKey}) | index($id)) == null)' |
        while read -r id; do
          curl -X DELETE "$base/config/${kind}/$id" >/dev/null
        done
    '';

  patchSection =
    section: value:
    optionalString (value != { }) ''
      curl -X PATCH -d @${jsonFile section value} "$base/config/${section}" >/dev/null
    '';

  # Applies cfg.settings through the REST API once syncthing is up
  initScript = pkgs.writeShellScript "syncthing-init" ''
    set -euo pipefail

    configXml=${escapeShellArg "${cfg.configDir}/config.xml"}
    until [ -s "$configXml" ]; do sleep 1; done
    apiKey=$(${pkgs.sed}/bin/sed -n 's:.*<apikey>\(.*\)</apikey>.*:\1:p' "$configXml")

    curl() {
      ${pkgs.curl}/bin/curl -sSfL -H "X-API-Key: $apiKey" \
        --retry 1000 --retry-delay 1 --retry-all-errors "$@"
    }
    base=${escapeShellArg "http://${cfg.guiAddress}/rest"}

    myID=$(curl "$base/system/status" | ${jq} -r .myID)

    ${syncItems "devices" "deviceID" devices cfg.overrideDevices}
    ${syncItems "folders" "id" folders cfg.overrideFolders}
    ${patchSection "options" cfg.settings.options}
    ${patchSection "gui" cfg.settings.gui}

    if curl "$base/config/restart-required" | ${jq} -e .requiresRestart >/dev/null; then
      curl -X POST "$base/system/restart" >/dev/null
    fi
  '';

  installFile = src: dest: ''
    ${pkgs.coreutils}/bin/install -D -m 400 -o ${escapeShellArg cfg.user} -g ${escapeShellArg cfg.group} \
      ${escapeShellArg src} ${escapeShellArg "${cfg.configDir}/${dest}"}
  '';

  # Runs as root (ExecStartPre=+) so cert/key may be root-only
  installKeys = pkgs.writeShellScript "syncthing-install-keys" ''
    set -eu
    ${optionalString (cfg.cert != null) (installFile cfg.cert "cert.pem")}
    ${optionalString (cfg.key != null) (installFile cfg.key "key.pem")}
  '';
in

{
  options.services.syncthing = {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to enable the Syncthing continuous file synchronization service.";
    };

    description = mkOption {
      type = types.str;
      default = "Syncthing — Continuous File Synchronization";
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
      default = "syncthing";
      description = "User to run Syncthing as.";
    };

    group = mkOption {
      type = types.str;
      default = "syncthing";
      description = "Group to run Syncthing as.";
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

    ports = mkOption {
      type = types.attrsOf types.anything;
      default = { };
      description = "Port contracts for this service.";
    };

    environment = mkOption {
      type = types.attrsOf types.str;
      default = { };
      description = "Environment variables for the service.";
    };

    package = mkOption {
      type = types.package;
      default = pkgs.syncthing;
      description = "Syncthing package to use.";
    };

    dataDir = mkOption {
      type = types.str;
      default = "/var/lib/syncthing";
      description = "Default sync folder path.";
    };

    configDir = mkOption {
      type = types.str;
      default = "${cfg.dataDir}/.config/syncthing";
      defaultText = literalExpression ''"''${cfg.dataDir}/.config/syncthing"'';
      description = "Syncthing configuration directory.";
    };

    guiAddress = mkOption {
      type = types.str;
      default = "127.0.0.1:8384";
      description = "Address and port for the Syncthing web GUI.";
    };

    openFirewall = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to open the firewall for Syncthing sync and discovery ports.";
    };

    extraFlags = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [ "--reset-deltas" ];
      description = "Extra flags passed to `syncthing serve`.";
    };

    cert = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = ''
        Path to the device certificate (`cert.pem`), copied into configDir
        at start. Together with `key` it determines the device ID.
      '';
    };

    key = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = ''
        Path to the device private key (`key.pem`), copied into configDir
        at start. Read as root, so it may be root-only.
      '';
    };

    overrideDevices = mkOption {
      type = types.bool;
      default = true;
      description = ''
        Whether to delete devices that are not declared in
        `settings.devices`, such as ones added through the web GUI. The
        local device is always kept. Only takes effect when `settings` is
        non-empty.
      '';
    };

    overrideFolders = mkOption {
      type = types.bool;
      default = true;
      description = ''
        Whether to delete folders that are not declared in
        `settings.folders`, such as ones added through the web GUI. Only
        takes effect when `settings` is non-empty.
      '';
    };

    settings = mkOption {
      default = { };
      description = ''
        Declarative Syncthing configuration, applied through the REST API by
        `syncthing-init.service` after Syncthing starts. Names mirror the
        REST config objects, see https://docs.syncthing.net/users/config.html.
      '';
      type = types.submodule {
        options = {
          options = mkOption {
            type = types.attrsOf jsonFormat.type;
            default = { };
            example = {
              relaysEnabled = false;
              urAccepted = -1;
            };
            description = "Global options (`/rest/config/options`).";
          };

          gui = mkOption {
            type = types.attrsOf jsonFormat.type;
            default = { };
            example = {
              theme = "black";
            };
            description = "GUI options (`/rest/config/gui`).";
          };

          devices = mkOption {
            default = { };
            description = "Peer devices, keyed by name.";
            type = types.attrsOf (
              types.submodule (
                { name, ... }:
                {
                  freeformType = jsonFormat.type;
                  options = {
                    id = mkOption {
                      type = types.str;
                      description = "Device ID.";
                    };
                    name = mkOption {
                      type = types.str;
                      default = name;
                      description = "Device name.";
                    };
                    autoAcceptFolders = mkOption {
                      type = types.bool;
                      default = false;
                      description = "Whether to automatically accept folders this device shares.";
                    };
                  };
                }
              )
            );
          };

          folders = mkOption {
            default = { };
            description = "Shared folders, keyed by name.";
            type = types.attrsOf (
              types.submodule (
                { name, ... }:
                {
                  freeformType = jsonFormat.type;
                  options = {
                    enable = mkOption {
                      type = types.bool;
                      default = true;
                      description = "Whether to share this folder.";
                    };
                    path = mkOption {
                      type = types.str;
                      description = "Local path of the folder.";
                    };
                    id = mkOption {
                      type = types.str;
                      default = name;
                      description = "Folder ID; must match on all devices.";
                    };
                    label = mkOption {
                      type = types.str;
                      default = name;
                      description = "Folder label shown in the GUI.";
                    };
                    type = mkOption {
                      type = types.enum [
                        "sendreceive"
                        "sendonly"
                        "receiveonly"
                        "receiveencrypted"
                      ];
                      default = "sendreceive";
                      description = "Folder type.";
                    };
                    devices = mkOption {
                      type = types.listOf types.str;
                      default = [ ];
                      description = "Names of devices from `settings.devices` to share with.";
                    };
                  };
                }
              )
            );
          };
        };
      };
    };
  };

  config = mkIf cfg.enable {
    services.syncthing = {
      command = "${cfg.package}/bin/syncthing";
      args = [
        "serve"
        "--no-browser"
        "--no-restart"
        "--config=${cfg.configDir}"
        "--data=${cfg.dataDir}"
        "--gui-address=${cfg.guiAddress}"
      ]
      ++ cfg.extraFlags;
      restartPolicy = "on-failure";

      environment = {
        STNORESTART = "1";
        HOME = cfg.dataDir;
      };

      ports = {
        gui = {
          port = guiPort;
          protocol = "tcp";
          transport = "http";
          hostname = null;
          path = "/";
          internal = true;
          openFirewall = false;
          tls = {
            enable = false;
            forceRedirect = true;
            acme = false;
          };
          healthCheck = {
            path = "/rest/noauth/health";
            interval = 30;
          };
        };
        sync = {
          port = 22000;
          protocol = "tcp";
          transport = "tcp";
          hostname = null;
          path = "/";
          internal = false;
          openFirewall = cfg.openFirewall;
          tls = {
            enable = false;
            forceRedirect = true;
            acme = false;
          };
          healthCheck = {
            path = null;
            interval = 30;
          };
        };
        discovery = {
          port = 21027;
          protocol = "udp";
          transport = "udp";
          hostname = null;
          path = "/";
          internal = false;
          openFirewall = cfg.openFirewall;
          tls = {
            enable = false;
            forceRedirect = true;
            acme = false;
          };
          healthCheck = {
            path = null;
            interval = 30;
          };
        };
      };

      systemd = {
        after = [ "network.target" ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          # Exit codes 3 and 4 request a restart (e.g. after a config change
          # through the REST API); with --no-restart systemd does it.
          SuccessExitStatus = "3 4";
          RestartForceExitStatus = "3 4";
        }
        // optionalAttrs (cfg.cert != null || cfg.key != null) {
          ExecStartPre = "+${installKeys}";
        };
      };
    };

    assertions = flatten (
      mapAttrsToList (
        fname: f:
        map (dev: {
          assertion = cfg.settings.devices ? ${dev};
          message = "services.syncthing.settings.folders.${fname}.devices references unknown device '${dev}'.";
        }) f.devices
      ) cfg.settings.folders
    );

    # Internal helper unit (like NixOS's syncthing-init)
    systemd.services.syncthing-init = mkIf hasSettings {
      description = "Apply declarative Syncthing configuration";
      after = [ "syncthing.service" ];
      wantedBy = [
        "multi-user.target"
        "syncthing.service"
      ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        User = cfg.user;
        Group = cfg.group;
        ExecStart = "${initScript}";
      };
    };

    users.users.${cfg.user} = {
      isSystemUser = true;
      uid = mkIf (cfg.user == "syncthing") (mkDefault config.ids.uids.syncthing);
      homeDirectory = cfg.dataDir;
      group = cfg.group;
      description = "Syncthing file synchronization user";
    };
    users.groups.${cfg.group}.gid = mkIf (cfg.group == "syncthing") (
      mkDefault config.ids.gids.syncthing
    );

    environment.systemPackages = [ cfg.package ];

    tmpfiles.rules = [
      {
        type = "directory";
        path = cfg.dataDir;
        mode = "0700";
        inherit (cfg) user group;
      }
      {
        type = "directory";
        path = cfg.configDir;
        mode = "0700";
        inherit (cfg) user group;
      }
    ];
  };
}
