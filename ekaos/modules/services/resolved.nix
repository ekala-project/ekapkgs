# systemd-resolved DNS resolver daemon
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.resolved;

  toResolvedValue =
    v:
    if isBool v then
      (if v then "yes" else "no")
    else if isList v then
      concatStringsSep " " v
    else
      toString v;

  resolvedRestart =
    {
      always = "always";
      on-failure = "on-failure";
      never = "no";
    }
    .${cfg.restartPolicy} or cfg.restartPolicy;

  hasSystemdOverrides =
    cfg.user != "systemd-resolve" || cfg.restartPolicy != "always" || cfg.systemd != { };

  resolvedConf = pkgs.writeText "resolved.conf" (
    "[Resolve]\n"
    + concatStringsSep "\n" (
      mapAttrsToList (k: v: if v == null then "" else "${k}=${toResolvedValue v}") cfg.settings
    )
    + "\n"
  );

in

{
  options.services.resolved = {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = "Whether to enable the systemd DNS resolver daemon (systemd-resolved).";
    };

    description = mkOption {
      type = types.str;
      default = "Network Name Resolution";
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
      default = "systemd-resolve";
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

    settings = mkOption {
      type = types.attrsOf (
        types.nullOr (
          types.oneOf [
            types.bool
            types.int
            types.str
            (types.listOf types.str)
          ]
        )
      );
      default = { };
      description = ''
        Settings for systemd-resolved written to /etc/systemd/resolved.conf.
        See resolved.conf(5) for all available options.
      '';
    };

    fallbackDns = mkOption {
      type = types.listOf types.str;
      default = [
        "1.1.1.1"
        "8.8.8.8"
        "1.0.0.1"
        "8.8.4.4"
      ];
      description = "Fallback DNS servers when no others are configured.";
    };

    dnssec = mkOption {
      type = types.enum [
        true
        false
        "allow-downgrade"
      ];
      default = false;
      description = ''
        Whether to enable DNSSEC validation.
        - true: enforce DNSSEC
        - false: disable DNSSEC
        - "allow-downgrade": validate when possible, permit unsigned otherwise
      '';
    };

    dnsOverTls = mkOption {
      type = types.enum [
        true
        false
        "opportunistic"
      ];
      default = false;
      description = ''
        Whether to use DNS-over-TLS.
        - true: require DNS-over-TLS
        - false: disable
        - "opportunistic": use when available
      '';
    };

    llmnr = mkOption {
      type = types.enum [
        true
        false
        "resolve"
      ];
      default = true;
      description = ''
        Whether to enable Link-Local Multicast Name Resolution.
        - true: enable both responding and resolving
        - false: disable
        - "resolve": only resolve, don't respond
      '';
    };
  };

  config = mkMerge [
    (mkIf (!cfg.enable) {
      # Remove our managed stub symlink before static /etc activation when
      # resolved is disabled so static networking.nameservers can restore
      # /etc/resolv.conf cleanly.
      system.activationScripts.resolved-cleanup = {
        deps = [ ];
        text = ''
          if [ -L /etc/resolv.conf ] && [ "$(readlink /etc/resolv.conf)" = "/run/systemd/resolve/stub-resolv.conf" ]; then
            rm -f /etc/resolv.conf
          fi
        '';
      };
      system.activationScripts.etc.deps = [ "resolved-cleanup" ];
    })

    (mkIf cfg.enable {
      # Merge structured options into settings
      services.resolved.settings = {
        DNS = mkDefault (config.networking.nameservers or [ ]);
        FallbackDNS = mkDefault cfg.fallbackDns;
        Domains = mkDefault (config.networking.search or [ ]);
        DNSSEC = mkDefault cfg.dnssec;
        DNSOverTLS = mkDefault cfg.dnsOverTls;
        LLMNR = mkDefault cfg.llmnr;
      };

      # Enable systemd's packaged systemd-resolved.service (which sets
      # User=systemd-resolve, RuntimeDirectory=systemd/resolve, and
      # CAP_NET_BIND_SERVICE). Keep the cross-platform command for runit.
      systemd.install.system."systemd-resolved.service".wantedBy =
        cfg.systemd.wantedBy or [ "sysinit.target" ];

      # Apply user/restartPolicy/systemd overrides via drop-in when customized
      systemd.services."systemd-resolved" = mkIf hasSystemdOverrides {
        overrideStrategy = "asDropin";
        after = cfg.systemd.after or [ ];
        wants = cfg.systemd.wants or [ ];
        requires = cfg.systemd.requires or [ ];
        before = cfg.systemd.before or [ ];
        unitConfig = cfg.systemd.unitConfig or { };
        serviceConfig =
          (cfg.systemd.serviceConfig or { })
          // optionalAttrs (cfg.user != "systemd-resolve") { User = cfg.user; }
          // optionalAttrs (cfg.restartPolicy != "always") { Restart = resolvedRestart; };
      };

      services.resolved.command = mkIf (config.serviceManager.runit.enable or false
      ) "${config.systemd.package}/lib/systemd/systemd-resolved";

      # Install resolved configuration
      environment.etc."systemd/resolved.conf".source = resolvedConf;

      # Disable static /etc/resolv.conf; activation links it to the runtime stub
      environment.etc."resolv.conf".enable = mkForce false;

      # Add resolve to NSS hosts database
      system.nssDatabases.hosts = mkOrder 501 [
        "resolve [!UNAVAIL=return]"
      ];

      # Create resolve user
      users.users.${cfg.user} = {
        isSystemUser = true;
        uid = mkDefault 153;
        group = cfg.user;
        description = "systemd Resolver";
      };
      users.groups.${cfg.user}.gid = mkDefault 153;

      # Point /etc/resolv.conf at systemd-resolved's runtime stub after /etc
      system.activationScripts.resolved = stringAfter [ "etc" "users" ] ''
        ln -sfn /run/systemd/resolve/stub-resolv.conf /etc/resolv.conf
      '';

      environment.systemPackages = [ config.systemd.package ];
    })
  ];
}
