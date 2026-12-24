# Static Web Server (SWS) service module
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.services.static-web-server;
  toml = pkgs.formats.toml { };
  configFilePath = toml.generate "config.toml" cfg.configuration;
in
{
  options = {
    services.static-web-server = {
      enable = lib.mkEnableOption "Static Web Server";
      listen = lib.mkOption {
        default = "[::]:8787";
        type = lib.types.str;
        description = ''
          The {manpage}`systemd.socket(5)` "ListenStream" used in static-web-server.socket.
          This is equivalent to SWS's "host" and "port" options.
          See here for specific syntax: <https://www.freedesktop.org/software/systemd/man/systemd.socket.html#ListenStream=>
        '';
      };
      root = lib.mkOption {
        type = lib.types.path;
        description = ''
          The location of files for SWS to serve. Equivalent to SWS's "root" config value.
          NOTE: This folder must exist before starting SWS.
        '';
      };
      configuration = lib.mkOption {
        default = { };
        type = toml.type;
        example = {
          general = {
            log-level = "error";
            directory-listing = true;
          };
        };
        description = ''
          Configuration for Static Web Server. See
          <https://static-web-server.net/configuration/config-file/>.
          NOTE: Don't set "host", "port", or "root" here. They will be ignored.
          Use the top-level "listen" and "root" options instead.
        '';
      };
    };
  };

  # EkaOS generates complete unit files which shadow packaged units of the
  # same name (rather than NixOS-style drop-in overrides), so the upstream
  # socket and service units are reproduced here in full.
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkgs.static-web-server ];
    systemd.sockets.static-web-server = {
      description = "Static Web Server Socket";
      wantedBy = [ "sockets.target" ];
      listenStreams = [ cfg.listen ];
      socketConfig.Accept = false;
    };
    systemd.services.static-web-server = {
      description = "Static Web Server";
      wants = [ "static-web-server.socket" ];
      after = [ "static-web-server.socket" ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "simple";
        ExecStart = "${pkgs.static-web-server}/bin/static-web-server --fd 0 --config-file ${configFilePath} --root ${cfg.root}";
        StandardInput = "fd:static-web-server.socket";
        StandardError = "journal";
        Restart = "always";
        RestartSec = 5;
        DynamicUser = true;
        NoNewPrivileges = true;
        PrivateTmp = true;
        ProtectSystem = "strict";
        # If the user is serving files from their home dir, override ProtectHome to allow that
        ProtectHome = if lib.hasPrefix "/home" cfg.root then "tmpfs" else "true";
        BindReadOnlyPaths = cfg.root;
        CapabilityBoundingSet = "";
        RestrictNamespaces = true;
        RestrictAddressFamilies = [
          "AF_UNIX"
          "~AF_UNIX"
        ];
        PrivateDevices = true;
        PrivateUsers = true;
        PrivateNetwork = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        ProcSubset = "pid";
        RestrictSUIDSGID = true;
        SystemCallArchitectures = "native";
        RestrictRealtime = true;
        LockPersonality = true;
        RemoveIPC = true;
        MemoryDenyWriteExecute = true;
        UMask = "077";
        ProtectHostname = true;
        SystemCallFilter = "@system-service";
        DevicePolicy = "strict";
        DeviceAllow = [
          "/dev/null rw"
          "/dev/random r"
          "/dev/urandom r"
        ];
      };
    };
  };
}
