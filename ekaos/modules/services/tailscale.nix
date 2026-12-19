# Tailscale — mesh VPN service
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.tailscale;

  settingsFormat = pkgs.formats.json { };

  # tailscaled's declarative config (ipn.ConfigVAlpha). Unlocked by default so
  # `tailscale up`/`login`/`set` keep working for anything not declared here.
  configFile = settingsFormat.generate "tailscaled.json" (
    {
      Version = "alpha0";
      Locked = false;
    }
    // cfg.settings
  );
in

{
  options.services.tailscale = {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to enable the Tailscale mesh VPN service.";
    };

    description = mkOption {
      type = types.str;
      default = "Tailscale Mesh VPN";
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
      description = "User to run Tailscale as.";
    };

    group = mkOption {
      type = types.str;
      default = "root";
      description = "Group to run Tailscale as.";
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
      default = pkgs.tailscale;
      description = "Tailscale package to use.";
    };

    port = mkOption {
      type = types.port;
      default = 41641;
      description = "UDP port for Tailscale WireGuard traffic.";
    };

    interfaceName = mkOption {
      type = types.str;
      default = "tailscale0";
      description = "Name of the Tailscale network interface.";
    };

    openFirewall = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to open the firewall for Tailscale UDP port.";
    };

    useRoutingFeatures = mkOption {
      type = types.enum [
        "none"
        "client"
        "server"
        "both"
      ];
      default = "none";
      example = "server";
      description = ''
        Kernel settings for subnet routers and exit nodes. `client` loosens
        reverse-path filtering so traffic from routes accepted with
        `--accept-routes` or an exit node is not dropped; `server` enables IP
        forwarding for advertising routes or acting as an exit node; `both`
        does both.
      '';
    };

    settings = mkOption {
      type = settingsFormat.type;
      default = { };
      example = literalExpression ''
        {
          AcceptRoutes = true;
          Hostname = "workstation";
          AuthKey = "file:/run/secrets/tailscale-authkey";
        }
      '';
      description = ''
        Node preferences applied by tailscaled at every start, written as a
        `--config` file (the `ipn.ConfigVAlpha` format; see `ipn/conf.go` in
        the Tailscale source for the fields). Values set here are reapplied
        on each start, so setting a preference back to `false` takes effect.

        `Version` defaults to `"alpha0"` and `Locked` to `false`, which keeps
        `tailscale up`/`set` usable for undeclared preferences. Note that in
        this mode `AcceptRoutes` defaults to `true` when unset. When empty,
        no config file is passed.
      '';
    };

    trustInterface = mkOption {
      type = types.bool;
      default = true;
      description = "Whether to trust the Tailscale network interface in the firewall.";
    };
  };

  config = mkIf cfg.enable {
    services.tailscale = {
      command = "${cfg.package}/bin/tailscaled";
      args = [
        "--port"
        (toString cfg.port)
        "--tun"
        cfg.interfaceName
      ]
      ++ optionals (cfg.settings != { }) [
        "--config"
        "${configFile}"
      ];
      restartPolicy = "on-failure";

      ports.wireguard = {
        port = cfg.port;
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

      systemd = {
        after = [ "network.target" ];
        wantedBy = [ "multi-user.target" ];
      };
    };

    environment.systemPackages = [ cfg.package ];

    boot.kernel.sysctl =
      optionalAttrs (cfg.useRoutingFeatures == "client" || cfg.useRoutingFeatures == "both") {
        "net.ipv4.conf.all.rp_filter" = mkOverride 900 2;
        "net.ipv4.conf.default.rp_filter" = mkOverride 900 2;
      }
      // optionalAttrs (cfg.useRoutingFeatures == "server" || cfg.useRoutingFeatures == "both") {
        "net.ipv4.conf.all.forwarding" = mkOverride 900 true;
        "net.ipv6.conf.all.forwarding" = mkOverride 900 true;
      };
  };
}
