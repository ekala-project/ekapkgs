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

  isClient = cfg.useRoutingFeatures == "client" || cfg.useRoutingFeatures == "both";
  isServer = cfg.useRoutingFeatures == "server" || cfg.useRoutingFeatures == "both";

  authKeyQuery =
    let
      paramToString = v: if isBool v then boolToString v else toString v;
      params = concatStringsSep "&" (
        mapAttrsToList (k: v: "${k}=${paramToString v}") (
          filterAttrs (_: v: v != null) cfg.authKeyParameters
        )
      );
    in
    optionalString (params != "") "?${params}";

  # Log in with the auth key whenever tailscaled is logged out, and wait
  # until the backend reports Running.
  autoconnectScript = ''
    getState() {
      tailscale status --json --peers=false | jq -r '.BackendState'
    }

    lastState=""
    while state="$(getState)"; do
      if [[ "$state" != "$lastState" ]]; then
        # https://github.com/tailscale/tailscale/blob/v1.72.1/ipn/backend.go#L24-L32
        case "$state" in
          NeedsLogin|NeedsMachineAuth|Stopped)
            echo "Server needs authentication, sending auth key"
            tailscale up --auth-key "$(cat ${escapeShellArg cfg.authKeyFile})${authKeyQuery}" ${escapeShellArgs cfg.extraUpFlags}
            ;;
          Running)
            echo "Tailscale is running"
            exit 0
            ;;
          *)
            echo "Waiting for Tailscale State = Running or systemd timeout"
            ;;
        esac
        echo "State = $state"
      fi
      lastState="$state"
      sleep .5
    done
  '';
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

    trustInterface = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Whether to add {option}`interfaceName` to
        {option}`networking.firewall.trustedInterfaces`, accepting all
        traffic that arrives over Tailscale.
      '';
    };

    permitCertUid = mkOption {
      type = types.nullOr types.nonEmptyStr;
      default = null;
      description = "Username or user ID of the user allowed to fetch Tailscale TLS certificates for the node.";
    };

    disableTaildrop = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to disable Taildrop (file sharing between devices).";
    };

    disableUpstreamLogging = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Whether to stop tailscaled from uploading its logs to Tailscale
        (`--no-logs-no-support`). Tailscale cannot help debug a node that
        sends no logs.
      '';
    };

    authKeyFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      example = "/run/secrets/tailscale_key";
      description = ''
        File containing a Tailscale auth key. When set, the
        `tailscaled-autoconnect` unit runs `tailscale up` with it whenever
        the node is logged out.
      '';
    };

    authKeyParameters = mkOption {
      type = types.submodule {
        options = {
          ephemeral = mkOption {
            type = types.nullOr types.bool;
            default = null;
            description = "Whether to register as an ephemeral node.";
          };
          reusable = mkOption {
            type = types.nullOr types.bool;
            default = null;
            description = "Whether the auth key can be reused.";
          };
          preauthorized = mkOption {
            type = types.nullOr types.bool;
            default = null;
            description = "Whether to skip manual device approval.";
          };
          baseURL = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Base URL of the Tailscale API.";
          };
        };
      };
      default = { };
      description = ''
        Extra parameters appended to the auth key, for OAuth client
        secrets. See <https://tailscale.com/kb/1215/oauth-clients#registering-new-nodes-using-oauth-credentials>.
      '';
    };

    extraUpFlags = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [ "--ssh" ];
      description = ''
        Extra flags passed to `tailscale up`. Only used together with
        {option}`authKeyFile`.
      '';
    };

    extraSetFlags = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [ "--advertise-exit-node" ];
      description = "Extra flags passed to `tailscale set` after tailscaled starts.";
    };

    extraDaemonFlags = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [ "--verbose=1" ];
      description = "Extra flags passed to tailscaled.";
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
        "--state=/var/lib/tailscale/tailscaled.state"
        "--socket=/run/tailscale/tailscaled.sock"
      ]
      ++ optional cfg.disableUpstreamLogging "--no-logs-no-support"
      ++ cfg.extraDaemonFlags;
      restartPolicy = "on-failure";

      environment =
        optionalAttrs (cfg.permitCertUid != null) { TS_PERMIT_CERT_UID = cfg.permitCertUid; }
        // optionalAttrs cfg.disableTaildrop { TS_DISABLE_TAILDROP = "true"; };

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
        # Keep the VPN up while a new configuration is activated
        stopIfChanged = false;
        serviceConfig = {
          RuntimeDirectory = "tailscale";
          RuntimeDirectoryMode = "0755";
          StateDirectory = "tailscale";
          StateDirectoryMode = "0700";
          CacheDirectory = "tailscale";
          CacheDirectoryMode = "0750";
          # Remove routes and firewall rules left behind by tailscaled
          ExecStopPost = "${cfg.package}/bin/tailscaled --cleanup";
        };
      };
    };

    # One-shot helpers (internal plumbing)
    systemd.services.tailscaled-autoconnect = mkIf (cfg.authKeyFile != null) {
      description = "Log in to Tailscale with an auth key";
      after = [ "tailscale.service" ];
      wants = [ "tailscale.service" ];
      wantedBy = [ "multi-user.target" ];
      path = [
        cfg.package
        pkgs.jq
      ];
      enableStrictShellChecks = true;
      script = autoconnectScript;
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        TimeoutStartSec = "90s";
      };
    };

    systemd.services.tailscaled-set = mkIf (cfg.extraSetFlags != [ ]) {
      description = "Apply tailscale set flags";
      after = [ "tailscale.service" ];
      wants = [ "tailscale.service" ];
      wantedBy = [ "multi-user.target" ];
      script = "${cfg.package}/bin/tailscale set ${escapeShellArgs cfg.extraSetFlags}";
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
    };

    environment.systemPackages = [ cfg.package ];

    networking.firewall.trustedInterfaces = mkIf cfg.trustInterface [ cfg.interfaceName ];

    boot.kernel.sysctl =
      optionalAttrs isClient {
        "net.ipv4.conf.all.rp_filter" = mkOverride 900 2;
        "net.ipv4.conf.default.rp_filter" = mkOverride 900 2;
      }
      // optionalAttrs isServer {
        "net.ipv4.conf.all.forwarding" = mkOverride 900 true;
        "net.ipv6.conf.all.forwarding" = mkOverride 900 true;
      };
  };
}
