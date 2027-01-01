# Caddy web server, as a TLS-terminating reverse proxy
#
# Caddy obtains and renews certificates itself (ACME HTTP-01/TLS-ALPN-01,
# with Let's Encrypt and ZeroSSL by default), so a site needs no
# security.acme configuration: name it in virtualHosts and point
# reverseProxy at the backend. A host name starting with http:// is
# served over plain HTTP with no certificate.
#
# Upstreams may use h2c:// to speak cleartext HTTP/2 to the backend, which
# gRPC services need.
#
# A site can instead use a certificate managed by security.acme (for
# example a wildcard or DNS-01 certificate) with useACMEHost.
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.caddy;

  certs = config.security.acme.certs;
  vhostCertNames = unique (
    filter (n: n != null) (mapAttrsToList (_: v: v.useACMEHost) cfg.virtualHosts)
  );

  mkCertOwnershipAssertion = import ../security/acme-cert-ownership-assertion.nix lib;

  vhostOpts =
    { name, ... }:
    {
      options = {
        hostName = mkOption {
          type = types.str;
          default = name;
          example = "http://localhost";
          description = ''
            Site address. A bare domain gets an automatic certificate;
            prefix it with http:// to serve plain HTTP.
          '';
        };

        serverAliases = mkOption {
          type = types.listOf types.str;
          default = [ ];
          example = [ "www.example.org" ];
          description = "Further addresses for the same site.";
        };

        useACMEHost = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "example.org";
          description = ''
            Name of a {option}`security.acme.certs` certificate to serve this
            site with, instead of letting Caddy obtain one itself. Useful
            for DNS-01 or wildcard certificates. This does not create the
            certificate or add names to it; declare it in
            {option}`security.acme.certs`. Caddy is reloaded on renewal.
          '';
        };

        reverseProxy = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "h2c://127.0.0.1:8080";
          description = ''
            Upstream to proxy every request of this site to. Use h2c:// for
            a backend that speaks cleartext HTTP/2 (gRPC).
          '';
        };

        reverseProxyConfig = mkOption {
          type = types.lines;
          default = "";
          example = "flush_interval -1";
          description = "Subdirectives for the reverse_proxy directive.";
        };

        extraConfig = mkOption {
          type = types.lines;
          default = "";
          description = "Further Caddyfile directives for this site.";
        };
      };
    };

  indent = s: concatMapStringsSep "\n" (l: if l == "" then "" else "\t" + l) (splitString "\n" s);

  mkReverseProxy =
    vhost:
    if vhost.reverseProxyConfig == "" then
      "reverse_proxy ${vhost.reverseProxy}"
    else
      ''
        reverse_proxy ${vhost.reverseProxy} {
        ${indent (removeSuffix "\n" vhost.reverseProxyConfig)}
        }'';

  mkVhost =
    vhost:
    let
      certDir = certs.${vhost.useACMEHost}.directory;
      body = concatStringsSep "\n" (
        optional (vhost.useACMEHost != null) "tls ${certDir}/cert.pem ${certDir}/key.pem"
        ++ optional (vhost.reverseProxy != null) (mkReverseProxy vhost)
        ++ optional (vhost.extraConfig != "") (removeSuffix "\n" vhost.extraConfig)
      );
    in
    ''
      ${concatStringsSep " " ([ vhost.hostName ] ++ vhost.serverAliases)} {
      ${indent body}
      }
    '';

  globalLines = concatStringsSep "\n" (
    optional (cfg.email != null) "email ${cfg.email}"
    ++ optional (cfg.acmeCA != null) "acme_ca ${cfg.acmeCA}"
    ++ optional (cfg.globalConfig != "") (removeSuffix "\n" cfg.globalConfig)
  );

  caddyfile = pkgs.writeText "Caddyfile" (
    optionalString (globalLines != "") ''
      {
      ${indent globalLines}
      }

    ''
    + concatMapStringsSep "\n" mkVhost (attrValues cfg.virtualHosts)
    + optionalString (cfg.extraConfig != "") "\n${cfg.extraConfig}"
  );

  caddyArgs = "--config ${cfg.configFile} --adapter caddyfile";
in

{
  options.services.caddy = {
    enable = mkEnableOption "the Caddy web server";

    package = mkOption {
      type = types.package;
      default = pkgs.caddy;
      defaultText = literalExpression "pkgs.caddy";
      description = "The Caddy package to run.";
    };

    user = mkOption {
      type = types.str;
      default = "caddy";
      description = "User Caddy runs as.";
    };

    group = mkOption {
      type = types.str;
      default = "caddy";
      description = "Group Caddy runs as.";
    };

    dataDir = mkOption {
      type = types.str;
      default = "/var/lib/caddy";
      description = ''
        State directory. Certificates and ACME account keys are kept under
        it, so it has to persist across reboots to stay within the CA's
        rate limits.
      '';
    };

    email = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "admin@example.org";
      description = "Email address for the ACME account (expiry notices).";
    };

    acmeCA = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "https://acme-staging-v02.api.letsencrypt.org/directory";
      description = "ACME directory to use instead of Caddy's defaults.";
    };

    globalConfig = mkOption {
      type = types.lines;
      default = "";
      example = "admin off";
      description = "Further lines for the Caddyfile's global options block.";
    };

    virtualHosts = mkOption {
      type = types.attrsOf (types.submodule vhostOpts);
      default = { };
      example = literalExpression ''
        {
          "cache.example.org".reverseProxy = "h2c://127.0.0.1:8080";
        }
      '';
      description = "Sites to serve.";
    };

    extraConfig = mkOption {
      type = types.lines;
      default = "";
      description = "Raw Caddyfile text appended after the generated sites.";
    };

    configFile = mkOption {
      type = types.path;
      default = caddyfile;
      defaultText = literalExpression "a Caddyfile generated from the options above";
      description = "Caddyfile to run. Overrides everything generated from the other options.";
    };

    environmentFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      example = "/run/secrets/caddy.env";
      description = ''
        Environment file, as in {manpage}`systemd.exec(5)`, read when Caddy
        starts. Use it to pass secrets such as DNS provider API tokens or
        ACME EAB credentials without putting them in the Nix store, and
        refer to them in the Caddyfile as `{$NAME}` (substituted when the
        config is loaded) or `{env.NAME}` (at runtime).
      '';
    };

    openFirewall = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to open TCP 80 and 443, and UDP 443 for HTTP/3.";
    };
  };

  config = mkIf cfg.enable {
    assertions = map (
      name:
      mkCertOwnershipAssertion {
        cert = certs.${name};
        groups = config.users.groups;
        services = [ (config.systemd.services.caddy // { name = "caddy"; }) ];
      }
    ) vhostCertNames;

    systemd.services.caddy = {
      description = "Caddy web server";
      after = [ "network-online.target" ] ++ map (n: "acme-${n}.service") vhostCertNames;
      wants = [ "network-online.target" ] ++ map (n: "acme-${n}.service") vhostCertNames;
      wantedBy = [ "multi-user.target" ];
      # A changed Caddyfile is applied with a reload, not a restart
      reloadIfChanged = true;

      environment = {
        HOME = cfg.dataDir;
        XDG_DATA_HOME = "${cfg.dataDir}/data";
        XDG_CONFIG_HOME = "${cfg.dataDir}/config";
      };

      serviceConfig = {
        Type = "notify";
        ExecStart = "${cfg.package}/bin/caddy run ${caddyArgs}";
        ExecReload = "${cfg.package}/bin/caddy reload ${caddyArgs} --force";
        Restart = "on-failure";
        TimeoutStopSec = "5s";
        User = cfg.user;
        Group = cfg.group;
        WorkingDirectory = cfg.dataDir;
        ReadWritePaths = cfg.dataDir;
        LimitNOFILE = 1048576;
        EnvironmentFile = mkIf (cfg.environmentFile != null) cfg.environmentFile;

        AmbientCapabilities = "CAP_NET_BIND_SERVICE";
        CapabilityBoundingSet = "CAP_NET_BIND_SERVICE";
        NoNewPrivileges = true;
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        PrivateDevices = true;
        ProtectKernelTunables = true;
        ProtectKernelModules = true;
        ProtectControlGroups = true;
        RestrictSUIDSGID = true;
        LockPersonality = true;
        RestrictAddressFamilies = "AF_UNIX AF_INET AF_INET6";
      };
    };

    # Created before the unit starts: ReadWritePaths must exist
    tmpfiles.rules = [
      {
        type = "directory";
        path = cfg.dataDir;
        mode = "0750";
        inherit (cfg) user group;
      }
    ];

    users.users = mkIf (cfg.user == "caddy") {
      caddy = {
        isSystemUser = true;
        uid = mkDefault config.ids.uids.caddy;
        group = cfg.group;
        homeDirectory = cfg.dataDir;
        description = "Caddy web server";
      };
    };

    users.groups = mkIf (cfg.group == "caddy") {
      caddy.gid = mkDefault config.ids.gids.caddy;
    };

    security.acme.certs = genAttrs vhostCertNames (_: {
      group = mkDefault cfg.group;
      reloadServices = [ "caddy.service" ];
    });

    environment.systemPackages = [ cfg.package ];

    networking.firewall = mkIf cfg.openFirewall {
      allowedTCPPorts = [
        80
        443
      ];
      allowedUDPPorts = [ 443 ];
    };
  };
}
