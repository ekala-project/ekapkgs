# security.acme: ACME (Let's Encrypt) certificates via lego
#
# Ported from NixOS (nixos/modules/security/acme/default.nix). The option
# interface and the generated units follow NixOS:
#
#   acme-setup.service               shared state, CA for self-signed certs
#   acme-account-<hash>.service      registers the ACME account
#   acme-<cert>.service              installs a self-signed placeholder until
#                                    a real certificate was obtained once
#   acme-order-renew-<cert>.service  orders/renews the real certificate
#   acme-renew-<cert>.timer          triggers acme-order-renew-<cert>
#   acme-finished-<cert>.target      reached once the order/renew job ran
#
# Certificates live in /var/lib/acme/<cert>/{cert,key,chain,fullchain,full}.pem,
# readable by security.acme.certs.<cert>.group.
#
# EkaOS differences:
#   - `security.acme.enable` additionally requests a certificate for every
#     hostname declared in a port contract with `tls.acme = true`
#     (networking.ports.acmeHosts). NixOS has no such option; certificates
#     are managed whenever `security.acme.certs` is non-empty, here too.
#   - acme-finished-<cert>.target is kept for configs written against older
#     NixOS releases.
#   - The acme user/group have static ids (ids.uids.acme / ids.gids.acme).
#   - Long-removed NixOS options (production, preliminarySelfsigned,
#     certs.<name>.user/allowKeysForGroup/extraDomains, ...) are not
#     recognised.
{
  config,
  lib,
  pkgs,
  ...
}:
let

  cfg = config.security.acme;
  user = if cfg.useRoot then "root" else "acme";
  systemctl = "${config.systemd.package}/bin/systemctl";

  # Hostnames from port contracts with tls.acme = true
  contractHosts = config.networking.ports.acmeHosts or [ ];

  # Used to calculate timer accuracy for coalescing
  numCerts = lib.length (builtins.attrNames cfg.certs);
  _24hSecs = 60 * 60 * 24;

  # The placerholder email address used by lego in case none gets passed
  placeholderEmail = "noemail@example.com";

  # Used to make unique paths for each cert/account config set
  mkHash = val: lib.substring 0 20 (builtins.hashString "sha256" val);
  mkAccountHash =
    acmeServer: data:
    mkHash (
      lib.concatStringsSep " " [
        (toString acmeServer)
        data.accountKeyType
        (if (data.email != null) then data.email else placeholderEmail)
      ]
    );
  accountDirRoot = "/var/lib/acme/.lego/accounts/";

  isIP =
    address:
    let
      isIPv6 = lib.length (lib.splitString ":" address) > 2;
      isIPv4 = (lib.match "^([0-9]+\\.){3}[0-9]+$" address) != null;
    in
    isIPv6 || isIPv4;

  isDomainName = name: !isIP name;

  # Lockdir is acme-setup.service's RuntimeDirectory.
  # Since that service is a oneshot with RemainAfterExit,
  # the folder will exist during all renewal services.
  lockdir = "/run/acme/";

  wrapInFlock =
    script:
    # explainer: https://stackoverflow.com/a/60896531
    ''
      maxConcurrentRenewals=${toString cfg.maxConcurrentRenewals}

      acquireLock() {
        echo "Waiting to acquire lock in ${lockdir}"
        while true; do
          for i in $(seq 1 $maxConcurrentRenewals); do
            exec {LOCKFD}> "${lockdir}/$i.lock"
            if ${pkgs.util-linux}/bin/flock -n ''${LOCKFD}; then
              return 0
            fi
            exec {LOCKFD}>&-
          done
          sleep 1;
        done
      }

      if [ "$maxConcurrentRenewals" -gt "0" ]; then
        acquireLock
      fi
    ''
    + script;

  # We need to collect all the ACME webroots to grant them write
  # access in the systemd service.
  webroots = lib.remove null (
    lib.unique (map (certAttrs: certAttrs.webroot) (lib.attrValues cfg.certs))
  );

  accounts = lib.concatMapAttrs (name: conf: {
    ${mkAccountHash conf.server conf} = {
      inherit (conf) accountKeyType server email;
    };
  }) cfg.certs;

  # There are many services required to make cert renewals work.
  # They all follow a common structure:
  #   - They inherit this commonServiceConfig
  #   - They all run as the acme user
  #   - They all use BindPath and StateDirectory where possible
  #     to set up a sort of build environment in /tmp
  # The Group can vary depending on what the user has specified in
  # security.acme.certs.<cert>.group on some of the services.
  commonServiceConfig = {
    Type = "oneshot";
    User = user;
    Group = "acme";
    UMask = "0022";
    StateDirectoryMode = "750";
    ProtectSystem = "strict";
    ReadWritePaths = [
      "/var/lib/acme"
      lockdir
    ]
    # Prevent runtime breakage by only adding non-overlapping paths.
    ++ (lib.filter (x: !(lib.strings.hasPrefix "/var/lib/acme/" x)) webroots);
    PrivateTmp = true;

    WorkingDirectory = "/tmp";

    CapabilityBoundingSet = [ "" ];
    DevicePolicy = "closed";
    LockPersonality = true;
    MemoryDenyWriteExecute = true;
    NoNewPrivileges = true;
    PrivateDevices = true;
    ProtectClock = true;
    ProtectHome = true;
    ProtectHostname = true;
    ProtectControlGroups = true;
    ProtectKernelLogs = true;
    ProtectKernelModules = true;
    ProtectKernelTunables = true;
    ProtectProc = "invisible";
    ProcSubset = "pid";
    RemoveIPC = true;
    RestrictAddressFamilies = [
      "AF_INET"
      "AF_INET6"
      "AF_UNIX"
      "AF_NETLINK"
    ];
    RestrictNamespaces = true;
    RestrictRealtime = true;
    RestrictSUIDSGID = true;
    SystemCallArchitectures = "native";
    SystemCallFilter = [
      # 1. allow a reasonable set of syscalls
      "@system-service @resources"
      # 2. and deny unreasonable ones
      "~@privileged"
      # 3. then allow the required subset within denied groups
      "@chown"
    ];
  };

  # Ensures that directories which are shared across all certs
  # exist and have the correct user and group, since group
  # is configurable on a per-cert basis.
  privilegedSetupScript = pkgs.writeShellScriptBin "acme-setup-privileged" (
    ''
      ${lib.optionalString cfg.defaults.enableDebugLogs "set -x"}
      set -euo pipefail
      cd /var/lib/acme
      chmod -R u=rwX,g=,o= .lego/accounts
      chown -R ${user} .lego/accounts
    ''
    + (lib.concatStringsSep "\n" (
      lib.mapAttrsToList (cert: data: ''
        for fixpath in ${lib.escapeShellArg cert} .lego/${lib.escapeShellArg cert}; do
          if [ -d "$fixpath" ]; then
            chmod -R u=rwX,g=rX,o= "$fixpath"
            chown -R ${user}:${data.group} "$fixpath"
          fi
        done
      '') certConfigs
    ))
  );

  setupService = {
    description = "Set up the ACME certificate renewal infrastructure";
    path = [ pkgs.minica ];

    script = ''
      ${lib.optionalString cfg.defaults.enableDebugLogs "set -x"}
      set -euo pipefail
      test -e ca/key.pem || minica \
        --ca-key ca/key.pem \
        --ca-cert ca/cert.pem \
        --domains selfsigned.local
    '';

    serviceConfig = commonServiceConfig // {
      # This script runs with elevated privileges, denoted by the +
      # ExecStartPre is used instead of ExecStart so that the `script` continues to work.
      ExecStartPre = "+${lib.getExe privilegedSetupScript}";

      # We don't want this to run every time a renewal happens
      RemainAfterExit = true;

      # StateDirectory entries are a cleaner, service-level mechanism
      # for dealing with persistent service data
      StateDirectory = [
        "acme"
        "acme/.lego"
        "acme/.lego/accounts"
        "acme/.minica"
      ];
      BindPaths = "/var/lib/acme/.minica:/tmp/ca";
      StateDirectoryMode = "0755";

      # Creates ${lockdir}. Earlier RemainAfterExit=true means
      # it does not get deleted immediately.
      RuntimeDirectory = "acme";
      RuntimeDirectoryMode = "0700";

      # Generally, we don't write anything that should be group accessible.
      # Group varies for most ACME units, and setup files are only used
      # under the acme user.
      UMask = "0077";
    };
  };

  certToConfig =
    cert: data:
    let
      acmeServer = data.server;
      useDns = data.dnsProvider != null;

      # Minica and lego have a "feature" which replaces * with _. We need
      # to make this substitution to reference the output files from both programs.
      # End users never see this since we rename the certs.
      keyName = builtins.replaceStrings [ "*" ] [ "_" ] data.domain;

      extraDomains = data.extraDomainNames;

      # Create hashes for cert data directories based on configuration
      # Flags are separated to avoid collisions
      hashData = ''
        ${lib.concatStringsSep " " data.extraLegoFlags} -
        ${lib.concatStringsSep " " data.extraLegoRunFlags} -
        ${lib.concatStringsSep " " data.extraLegoRenewFlags} -
        ${toString acmeServer} ${toString data.dnsProvider}
        ${toString data.ocspMustStaple} ${data.keyType} -
        ${toString accountHash}
      ''
      + lib.optionalString (data.csr != null) " - ${data.csr}"
      + lib.optionalString (data.profile != null) " - ${data.profile}";
      certDir = mkHash hashData;
      accountHash = (mkAccountHash acmeServer data);
      accountDir = accountDirRoot + accountHash;

      protocolOpts =
        if useDns then
          (
            [
              "--dns"
              data.dnsProvider
            ]
            ++ lib.optionals (!data.dnsAuthoritativePropagationCheck) [
              "--dns.propagation.disable-ans"
            ]
            ++ lib.optionals (!data.dnsRecursivePropagationCheck) [
              "--dns.propagation.disable-rns"
            ]
            ++ lib.optionals (data.dnsResolver != null) [
              "--dns.resolvers"
              data.dnsResolver
            ]
          )
        else if data.s3Bucket != null then
          [
            "--http"
            "--http.s3-bucket"
            data.s3Bucket
          ]
        else if data.listenHTTP != null then
          [
            "--http"
            "--http.address"
            data.listenHTTP
          ]
        else
          [
            "--http"
            "--http.webroot"
            data.webroot
          ];

      commonOpts = [
        "--accept-tos" # Checking the option is covered by the assertions
        "--path"
        "."
      ]
      # e-mail is added here so that lego can find the account
      ++ lib.optionals (data.email != null) [
        "--email"
        data.email
      ]
      ++ protocolOpts
      ++ lib.optionals (acmeServer != null) [
        "--server"
        acmeServer
      ]
      ++ lib.optionals (data.csr != null) [
        "--csr"
        data.csr
      ]
      ++ lib.optionals (data.csr == null) [
        "--key-type"
        data.keyType
        "-d"
        data.domain
      ]
      ++ lib.concatMap (name: [
        "-d"
        name
      ]) extraDomains
      ++ data.extraLegoFlags;

      # `lego run` renews when its state still contains a certificate resource. The full
      # path is also a recovery path, so force renewal without an ARI `replaces`
      # identifier that may refer to a stale certificate.
      runOpts = lib.escapeShellArgs (
        [ "run" ]
        ++ commonOpts
        ++ [
          "--no-random-sleep"
          "--renew-force"
          "--ari-disable"
        ]
        ++ lib.optionals (data.csr == null) [ "--force-cert-domains" ]
        ++ lib.optionals data.ocspMustStaple [ "--must-staple" ]
        ++ lib.optionals (data.profile != null) [ "--profile=${data.profile}" ]
        ++ data.extraLegoRunFlags
      );
      renewOpts = lib.escapeShellArgs (
        [ "run" ]
        ++ commonOpts
        ++ [ "--no-random-sleep" ]
        ++ lib.optionals (data.csr == null) [ "--force-cert-domains" ]
        ++ lib.optionals data.ocspMustStaple [ "--must-staple" ]
        ++ lib.optionals (data.profile != null) [ "--profile=${data.profile}" ]
        ++ data.extraLegoRenewFlags
      );

      certificateKey = if data.csrKey != null then "${data.csrKey}" else "certificates/${keyName}.key";

      selfsignedDomains = [ data.domain ] ++ extraDomains;
      minicaArgs = lib.escapeShellArgs (
        [
          "--ca-key"
          "ca/key.pem"
          "--ca-cert"
          "ca/cert.pem"
        ]
        ++ (
          let
            names = lib.filter isDomainName selfsignedDomains;
          in
          lib.optionals (names != [ ]) [
            "--domains"
            (lib.concatStringsSep "," names)
          ]
        )
        ++ (
          let
            ips = lib.filter isIP selfsignedDomains;
          in
          lib.optionals (ips != [ ]) [
            "--ip-addresses"
            (lib.concatStringsSep "," ips)
          ]
        )
      );
    in
    {
      inherit accountHash cert;

      group = data.group;

      renewTimer = {
        description = "Renew ACME Certificate for ${cert}";
        wantedBy = [ "timers.target" ];
        # Avoid triggering certificate renewals accidentally when switching.
        onlyManualStart = true;
        timerConfig = {
          OnCalendar = data.renewInterval;
          Unit = "acme-order-renew-${cert}.service";
          Persistent = "yes";

          # Allow systemd to pick a convenient time within the day
          # to run the check.
          # This allows the coalescing of multiple timer jobs.
          # We divide by the number of certificates so that if you
          # have many certificates, the renewals are distributed over
          # the course of the day to avoid rate limits.
          AccuracySec = "${toString (_24hSecs / numCerts)}s";
          # Skew randomly within the day, per https://letsencrypt.org/docs/integration-guide/.
          RandomizedDelaySec = data.renewJitter;
          FixedRandomDelay = true;
        };
      };

      # Compatibility with older NixOS releases, where services ordered
      # themselves after this target to wait for the real certificate.
      finishedTarget = {
        description = "ACME certificate for ${cert} ordered";
        wants = [
          "acme-${cert}.service"
          "acme-order-renew-${cert}.service"
        ];
        after = [
          "acme-${cert}.service"
          "acme-order-renew-${cert}.service"
        ];
      };

      baseService = {
        description = "Ensure certificate for ${cert}";

        wantedBy = [ "multi-user.target" ];

        after = [ "acme-setup.service" ];

        # Whenever this service starts (on boot, through dependencies, through
        # changes) we trigger the acme-order-renew service to give it a chance
        # to catch up with the potentially changed config.
        wants = [
          "acme-setup.service"
          "acme-order-renew-${cert}.service"
        ];
        before = [ "acme-order-renew-${cert}.service" ];

        restartTriggers = [
          config.systemd.services."acme-order-renew-${cert}".script
        ];

        path = [ pkgs.minica ];

        unitConfig = {
          StartLimitIntervalSec = 0;
        };

        serviceConfig = commonServiceConfig // {
          Group = data.group;
          UMask = "0027";

          RemainAfterExit = true;

          StateDirectory = "acme/${cert}";

          BindPaths = [
            "/var/lib/acme/.minica:/tmp/ca"
            "/var/lib/acme/${cert}:/tmp/out"
          ];
        };

        # Working directory will be /tmp
        # minica will output to a folder sharing the name of the first domain
        # in the list, which will be ${data.domain}
        script = wrapInFlock ''
          set -ex

          # Regenerate self-signed certificates (in case the SANs change) until we
          # have seen a succesfull ACME certificate at least once.
          if [ -e out/acme-success ]; then
            exit 0
          fi

          minica ${minicaArgs}

          # Create files to match directory layout for real certificates
          (
            cd '${keyName}'
            cp -vp cert.pem ../out/cert.pem
            cp -vp key.pem ../out/key.pem
          )
          cat out/cert.pem ca/cert.pem > out/fullchain.pem
          cp ca/cert.pem out/chain.pem
          cat out/key.pem out/fullchain.pem > out/full.pem

          # Fix up the output files to adhere to the group and
          # have consistent permissions. This needs to be kept
          # consistent with the acme-setup script above.
          for fixpath in out certificates; do
            if [ -d "$fixpath" ]; then
              chmod -R u=rwX,g=rX,o= "$fixpath"
              chown -R ${user}:${data.group} "$fixpath"
            fi
          done
        '';
      };

      orderRenewService = {
        description = "Order (and renew) ACME certificate for ${cert}";
        after = [
          "network.target"
          "network-online.target"
          "acme-setup.service"
          "nss-lookup.target"
          "acme-${cert}.service"
          "acme-account-${accountHash}.service"
        ];
        wants = [
          "network-online.target"
          "acme-setup.service"
          "acme-${cert}.service"
        ];
        requires = [
          "acme-account-${accountHash}.service"
        ];

        path = with pkgs; [
          lego
          coreutils
          diffutils
          openssl
        ];

        serviceConfig =
          commonServiceConfig
          // {
            Group = data.group;

            RestartSec = data.renewIntervalFailed;

            Restart = "on-failure";

            # Keep in mind that these directories will be deleted if the user runs
            # systemctl clean --what=state
            # acme/.lego/${cert} is listed for this reason.
            StateDirectory = [
              "acme/${cert}"
              "acme/.lego/${cert}"
              "acme/.lego/${cert}/${certDir}"
              "acme/.lego/accounts/${accountHash}"
            ];

            BindPaths = [
              "${accountDir}:/tmp/accounts"
              "/var/lib/acme/${cert}:/tmp/out"
              "/var/lib/acme/.lego/${cert}/${certDir}:/tmp/certificates"
            ];

            EnvironmentFile = data.environmentFile;

            Environment = lib.mapAttrsToList (k: v: ''"${k}=%d/${k}"'') data.credentialFiles;

            LoadCredential = lib.mapAttrsToList (k: v: "${k}:${v}") data.credentialFiles;

            # Run as root (Prefixed with +)
            ExecStartPost =
              "+"
              + (pkgs.writeShellScript "acme-postrun" ''
                cd /var/lib/acme/${lib.escapeShellArg cert}
                if [ -e renewed ]; then
                  rm renewed
                  ${data.postRun}
                  ${lib.optionalString (
                    data.reloadServices != [ ]
                  ) "${systemctl} --no-block try-reload-or-restart ${lib.escapeShellArgs data.reloadServices}"}
                fi
              '');
          }
          //
            lib.optionalAttrs
              (data.listenHTTP != null && lib.toInt (lib.last (lib.splitString ":" data.listenHTTP)) < 1024)
              {
                CapabilityBoundingSet = [ "CAP_NET_BIND_SERVICE" ];
                AmbientCapabilities = [ "CAP_NET_BIND_SERVICE" ];
              };

        # Working directory will be /tmp
        script = wrapInFlock ''
          ${lib.optionalString data.enableDebugLogs "set -x"}
          set -euo pipefail

          # This reimplements the expiration date check, but without querying
          # the acme server first. By doing this offline, we avoid errors
          # when the network or DNS are unavailable, which can happen during
          # a configuration switch.
          is_expiration_skippable() {
            pem=$1

            # This function relies on set -e to exit early if any of the
            # conditions or programs fail.

            [[ -e $pem ]]

            # Read certificate valid duration
            not_before=$(openssl x509 -in "$pem" -noout -startdate | cut -d= -f2)
            not_after=$(openssl x509 -in "$pem" -noout -enddate | cut -d= -f2)

            # Convert timestamp to seconds since epoch
            not_before_epoch=$(date -d "$not_before" +%s)
            not_after_epoch=$(date -d "$not_after" +%s)
            now_epoch=$(date +%s)

            # Determine total and remaining duration
            total_duration=$((not_after_epoch - not_before_epoch))
            remaining_duration=$((not_after_epoch - now_epoch))

            ${
              if (data.validMinDays != null) then
                ''
                  # Convert to days and round down
                  total_days=$((total_duration / 86400))
                  remaining_days=$((remaining_duration / 86400))

                  [[ $remaining_days -gt ${toString data.validMinDays} ]]
                ''
              else
                ''
                  # Recreate --dynamic logic from lego
                  if (( total_duration < 864000 )); then
                    # 1/2 for shortlived certificates with total lifetime < 10 days
                    threshold=$(( total_duration / 2))
                  else
                    # 1/3 for longer validity durations with total lifetime >= 10 days
                    threshold=$(( total_duration / 3))
                  fi

                  [[ $remaining_duration -gt $threshold ]]
                ''
            }
          }

          # Saftey belt: check whether the account key exists.
          # If not, something went wrong and we could run into concurrency and permssion issues here,
          # when lego run would try to create the account
          if [ ! -n "$(find accounts -name ${
            lib.escapeShellArg (if (data.email != null) then data.email else placeholderEmail)
          }.key)" ]; then
            echo "The account key doesn't exist even though it should have been created by acme-account-${accountHash}.service" >&2
            exit 1
          fi

          # Check if the existing certificate can be renewed.
          if [ -e '${certificateKey}' ] && [ -e 'certificates/${keyName}.crt' ];
          then
            # Even if a cert is not expired, it may be revoked by the CA.
            # Try to renew, and silently fail if the cert is not expired.
            if ! lego ${renewOpts} ${
              if data.validMinDays != null then "--renew-days ${toString data.validMinDays}" else ""
            }; then
              if is_expiration_skippable out/full.pem; then
                echo 1>&2 "ekaos-acme: Ignoring failed renewal because expiration isn't due yet"
              else
                # High number to avoid Systemd reserved codes.
                exit 11
              fi
            fi
          # Do a full run
          elif ! lego ${runOpts}; then
            # Produce a nice error for those doing their first switch with these certs
            echo Failed to fetch certificates. \
              This may mean your DNS records are set up incorrectly. \
              Self-signed certs are in place and dependant services will still start.
            # Exit 10 so that users can potentially amend SuccessExitStatus to ignore this error.
            # High number to avoid Systemd reserved codes.
            exit 10
          fi

          touch out/acme-success

          # Copy all certs to the "real" certs directory
          # lego has only an interesting subset of files available,
          # construct reasonably compatible files that clients can consume
          # as expected.
          if ! cmp -s 'certificates/${keyName}.crt' out/fullchain.pem; then
            touch out/renewed
            echo Installing new certificate
            cp -vp 'certificates/${keyName}.crt' out/fullchain.pem
            cp -vp '${certificateKey}' out/key.pem
            cp -vp 'certificates/${keyName}.issuer.crt' out/chain.pem
            ln -sf fullchain.pem out/cert.pem
            cat out/key.pem out/fullchain.pem > out/full.pem
          fi

          # Keep permissions consistent. Needs to be in sync with the other scripts.
          for fixpath in out certificates; do
            if [ -d "$fixpath" ]; then
              chmod -R u=rwX,g=rX,o= "$fixpath"
              chown -R ${user}:${data.group} "$fixpath"
            fi
          done
        '';
      };
    };

  certConfigs = lib.mapAttrs certToConfig cfg.certs;

  # These options can be specified within
  # security.acme.defaults or security.acme.certs.<name>
  inheritableModule =
    isDefaults:
    { config, ... }:
    let
      defaultAndText = name: default: {
        # When ! isDefaults then this is the option declaration for the
        # security.acme.certs.<name> path, which has the extra inheritDefaults
        # option, which if disabled means that we can't inherit it
        default = if isDefaults || !config.inheritDefaults then default else cfg.defaults.${name};
        # The docs however don't need to depend on inheritDefaults, they should
        # stay constant.
        defaultText =
          if isDefaults then default else lib.literalExpression "config.security.acme.defaults.${name}";
      };
    in
    {
      options = {
        validMinDays = lib.mkOption {
          type = lib.types.nullOr lib.types.int;
          inherit (defaultAndText "validMinDays" null) default defaultText;
          description = ''
            Minimum remaining validity before renewal in days.

            If unset, the renewal time is calculated dynamically:
            - for regular certificates, renewal occurs when less than one-third of the lifetime remains
            - for short-lived certificates, renewal occurs when less than half of the lifetime remains
          '';
        };

        renewInterval = lib.mkOption {
          type = lib.types.str;
          inherit (defaultAndText "renewInterval" "daily") default defaultText;
          description = ''
            Systemd calendar expression when to check for renewal. See
            {manpage}`systemd.time(7)`.

            If you reduce this from daily you might also want to adapt {option}`security.acme.defaults.renewJitter`.
          '';
        };

        renewIntervalFailed = lib.mkOption {
          type = lib.types.str;
          inherit (defaultAndText "renewIntervalFailed" "${toString (60 * 15)}") default defaultText;
          description = ''
            Systemd time-span value when to retry a renewal in case the service has failed.
            See {manpage}`systemd.time(7)`

            Let's Encrypt Failed Validation Limit allows 5 retries per hour, per account, hostname and hour.
            The default avoids eating them all up if something is misconfigured upon the first try.
          '';
        };

        renewJitter = lib.mkOption {
          type = lib.types.str;
          inherit (defaultAndText "renewJitter" "24h") default defaultText;
          description = ''
            Maximum jitter applied to a timer to stretch its execution
            intervals to prevent multiple timers from firing simultaneously. See
            `RandomizedDelaySecs=` in {manpage}`systemd.timer(5)`.
          '';
        };

        enableDebugLogs = lib.mkEnableOption "debug logging for this certificate" // {
          inherit (defaultAndText "enableDebugLogs" true) default defaultText;
        };

        webroot = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          inherit (defaultAndText "webroot" null) default defaultText;
          example = "/var/lib/acme/acme-challenge";
          description = ''
            Where the webroot of the HTTP vhost is located.
            {file}`.well-known/acme-challenge/` directory
            will be created below the webroot if it doesn't exist.
            `http://example.org/.well-known/acme-challenge/` must also
            be available (notice unencrypted HTTP).
          '';
        };

        server = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          inherit (defaultAndText "server" "https://acme-v02.api.letsencrypt.org/directory")
            default
            defaultText
            ;
          example = "https://acme-staging-v02.api.letsencrypt.org/directory";
          description = ''
            ACME Directory Resource URI.
            Defaults to Let's Encrypt's production endpoint.
            For testing Let's Encrypt's [staging endpoint](https://letsencrypt.org/docs/staging-environment/)
            should be used to avoid the rather tight rate limit on the production endpoint.
          '';
        };

        email = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          inherit (defaultAndText "email" null) default defaultText;
          description = ''
            Email address for account creation and correspondence from the CA.
            It is recommended to use the same email for all certs to avoid account
            creation limits.
          '';
        };

        group = lib.mkOption {
          type = lib.types.str;
          inherit (defaultAndText "group" "acme") default defaultText;
          description = "Group running the ACME client.";
        };

        reloadServices = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          inherit (defaultAndText "reloadServices" [ ]) default defaultText;
          description = ''
            The list of systemd services to call `systemctl try-reload-or-restart`
            on.
          '';
        };

        postRun = lib.mkOption {
          type = lib.types.lines;
          inherit (defaultAndText "postRun" "") default defaultText;
          example = "cp full.pem backup.pem";
          description = ''
            Commands to run after new certificates go live. Note that
            these commands run as the root user.

            Executed in the same directory with the new certificate.
          '';
        };

        keyType = lib.mkOption {
          type = lib.types.str;
          inherit (defaultAndText "keyType" "ec384") default defaultText;
          description = ''
            Key type to use for private keys.
            For an up to date list of supported values check the --key-type option
            at <https://go-acme.github.io/lego/references/ref-flags/index.html#options>.
          '';
        };

        accountKeyType = lib.mkOption {
          type = lib.types.str;
          inherit (defaultAndText "accountKeyType" "ec256") default defaultText;
          description = ''
            Key type to use for ACME account private keys.
          '';
        };

        listenHTTP = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          inherit (defaultAndText "listenHTTP" null) default defaultText;
          example = ":1360";
          description = ''
            Interface and port to listen on to solve HTTP challenges
            in the form `[INTERFACE]:PORT`.
            If you use a port other than 80, you must proxy port 80 to this port.
          '';
        };

        dnsProvider = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          inherit (defaultAndText "dnsProvider" null) default defaultText;
          example = "route53";
          description = ''
            DNS Challenge provider. For a list of supported providers, see the "code"
            field of the DNS providers listed at <https://go-acme.github.io/lego/dns/>.
          '';
        };

        dnsResolver = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          inherit (defaultAndText "dnsResolver" null) default defaultText;
          example = "1.1.1.1:53";
          description = ''
            Set the resolver to use for performing recursive DNS queries. Supported:
            host:port. The default is to use the system resolvers.
          '';
        };

        environmentFile = lib.mkOption {
          type = lib.types.nullOr lib.types.path;
          inherit (defaultAndText "environmentFile" null) default defaultText;
          description = ''
            Path to an EnvironmentFile for the cert's service containing any required and
            optional environment variables for your selected dnsProvider.
            To find out what values you need to set, consult the documentation at
            <https://go-acme.github.io/lego/dns/> for the corresponding dnsProvider.
          '';
          example = "/var/src/secrets/example.org-route53-api-token";
        };

        credentialFiles = lib.mkOption {
          type = lib.types.attrsOf (lib.types.path);
          inherit (defaultAndText "credentialFiles" { }) default defaultText;
          description = ''
            Environment variables suffixed by "_FILE" or "_PATH" to set for the
            cert's service for your selected dnsProvider.
            To find out what values you need to set, consult the documentation at
            <https://go-acme.github.io/lego/dns/> for the corresponding dnsProvider.
            This allows to securely pass credential files to lego by leveraging systemd
            credentials.
          '';
          example = lib.literalExpression ''
            {
              "DNSUPDATE_TSIG_SECRET_FILE" = "/run/secrets/tsig-secret-example.org";
            }
          '';
        };

        dnsAuthoritativePropagationCheck = lib.mkOption {
          type = lib.types.bool;
          inherit (defaultAndText "dnsAuthoritativePropagationCheck" true) default defaultText;
          description = ''
            Toggles lego's authoritative DNS propagation check, which is used
            alongside DNS-01 challenge to ensure the DNS entries required are
            available.
          '';
        };

        dnsRecursivePropagationCheck = lib.mkOption {
          type = lib.types.bool;
          inherit (defaultAndText "dnsRecursivePropagationCheck" false) default defaultText;
          description = ''
            Toggles lego's recursive DNS propagation check, which is used
            alongside DNS-01 challenge to ensure the DNS entries required are
            available. Recursive DNS queries can result in negative caching,
            which can break the propagation check.
          '';
        };

        ocspMustStaple = lib.mkOption {
          type = lib.types.bool;
          inherit (defaultAndText "ocspMustStaple" false) default defaultText;
          description = ''
            Turns on the OCSP Must-Staple TLS extension.
            Make sure you know what you're doing! Let's Encrypt no longer
            supports OCSP.
          '';
        };

        profile = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          inherit (defaultAndText "profile" null) default defaultText;
          description = ''
            The certificate profile to choose if the CA offers multiple profiles.
          '';
        };

        extraLegoFlags = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          inherit (defaultAndText "extraLegoFlags" [ ]) default defaultText;
          description = ''
            Additional flags to pass to both `lego run` invocations.
          '';
        };

        extraLegoRenewFlags = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          inherit (defaultAndText "extraLegoRenewFlags" [ ]) default defaultText;
          description = ''
            Additional flags to pass to the non-forced renewal `lego run` invocation.
          '';
        };

        extraLegoRunFlags = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          inherit (defaultAndText "extraLegoRunFlags" [ ]) default defaultText;
          description = ''
            Additional flags to pass to the forced obtain/reissue `lego run` invocation.
          '';
        };
      };
    };

  certOpts =
    { name, ... }:
    {
      options = {
        directory = lib.mkOption {
          type = lib.types.str;
          readOnly = true;
          default = "/var/lib/acme/${name}";
          description = "Directory where certificate and other state is stored.";
        };

        domain = lib.mkOption {
          type = lib.types.str;
          default = name;
          description = "Domain to fetch certificate for (defaults to the entry name).";
        };

        csr = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Path to a certificate signing request to apply when fetching the certificate.";
        };

        csrKey = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Path to the private key to the matching certificate signing request.";
        };

        extraDomainNames = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          example = lib.literalExpression ''
            [
              "example.org"
              "mydomain.org"
            ]
          '';
          description = ''
            A list of extra domain names, which are included in the one certificate to be issued.
          '';
        };

        s3Bucket = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          example = "acme";
          description = ''
            S3 bucket name to use for HTTP-01 based challenges. Challenges will be written to the S3 bucket.
          '';
        };

        inheritDefaults = lib.mkOption {
          default = true;
          example = true;
          description = "Whether to inherit values set in `security.acme.defaults` or not.";
          type = lib.types.bool;
        };
      };
    };

in
{

  options = {
    security.acme = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Whether to request certificates for the hostnames of port contracts
          with `tls.acme = true` ({option}`networking.ports.acmeHosts`).
          Those are added to {option}`security.acme.certs`, using the HTTP-01
          webroot {file}`/var/lib/acme/acme-challenge` unless the defaults
          name another challenge.

          This is an EkaOS extension. Certificates listed in
          {option}`security.acme.certs` are managed whether or not this is set.
        '';
      };

      acceptTerms = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Accept the CA's terms of service. The default provider is Let's Encrypt,
          you can find their ToS at <https://letsencrypt.org/repository/>.
        '';
      };

      useRoot = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = ''
          Whether to use the root user when generating certs. This is not recommended
          for security + compatibility reasons.
        '';
      };

      defaults = lib.mkOption {
        type = lib.types.submodule (inheritableModule true);
        default = { };
        description = ''
          Default values inheritable by all configured certs. You can
          use this to define options shared by all your certs. These defaults
          can also be ignored on a per-cert basis using the
          {option}`security.acme.certs.''${cert}.inheritDefaults` option.
        '';
      };

      certs = lib.mkOption {
        default = { };
        type =
          with lib.types;
          attrsOf (submodule [
            (inheritableModule false)
            certOpts
          ]);
        description = ''
          Attribute set of certificates to get signed and renewed. Creates
          `acme-''${cert}.service`, `acme-order-renew-''${cert}.service` and
          `acme-renew-''${cert}.timer` systemd units for
          each certificate defined here. Other services can add dependencies
          to those units if they rely on the certificates being present,
          or trigger restarts of the service if certificates get renewed.
        '';
        example = lib.literalExpression ''
          {
            "example.com" = {
              webroot = "/var/lib/acme/acme-challenge/";
              email = "foo@example.com";
              extraDomainNames = [ "www.example.com" "foo.example.com" ];
            };
            "bar.example.com" = {
              webroot = "/var/lib/acme/acme-challenge/";
              email = "bar@example.com";
            };
          }
        '';
      };

      maxConcurrentRenewals = lib.mkOption {
        default = 5;
        type = lib.types.int;
        description = ''
          Maximum number of concurrent certificate generation or renewal jobs. All other
          jobs will queue and wait running jobs to finish. Reduces the system load of
          certificate generation.

          Set to `0` to allow unlimited number of concurrent job runs.
        '';
      };
    };
  };

  imports = [
    (lib.mkChangedOptionModule [ "security" "acme" "email" ] [ "security" "acme" "defaults" "email" ] (
      config: config.security.acme.email
    ))
    (lib.mkChangedOptionModule [ "security" "acme" "server" ] [ "security" "acme" "defaults" "server" ]
      (config: config.security.acme.server)
    )
    (lib.mkChangedOptionModule
      [ "security" "acme" "renewInterval" ]
      [ "security" "acme" "defaults" "renewInterval" ]
      (config: config.security.acme.renewInterval)
    )
    (lib.mkChangedOptionModule
      [ "security" "acme" "validMinDays" ]
      [ "security" "acme" "defaults" "validMinDays" ]
      (config: config.security.acme.validMinDays)
    )
    # Earlier EkaOS-only options
    (lib.mkChangedOptionModule
      [ "security" "acme" "renewDays" ]
      [ "security" "acme" "defaults" "validMinDays" ]
      (config: config.security.acme.renewDays)
    )
    (lib.mkRemovedOptionModule [
      "security"
      "acme"
      "certDir"
    ] "Certificates are kept in /var/lib/acme/<cert>; use security.acme.certs.<cert>.directory.")
  ];

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {
      security.acme.certs = lib.genAttrs contractHosts (_: {
        webroot = lib.mkIf (
          cfg.defaults.webroot == null && cfg.defaults.dnsProvider == null && cfg.defaults.listenHTTP == null
        ) (lib.mkDefault "/var/lib/acme/acme-challenge");
      });
    })

    (lib.mkIf (cfg.certs != { }) {

      assertions = [
        {
          assertion = cfg.acceptTerms;
          message = ''
            You must accept the CA's terms of service before using
            the ACME module by setting `security.acme.acceptTerms`
            to `true`. For Let's Encrypt's ToS see https://letsencrypt.org/repository/
          '';
        }
      ]
      ++ (builtins.concatLists (
        lib.mapAttrsToList (cert: data: [
          # * in the cert value breaks building of systemd services, and makes
          # referencing them as a user quite weird too. Best practice is to use
          # the domain option.
          {
            assertion = !lib.hasInfix "*" cert;
            message = ''
              The cert option path `security.acme.certs.${cert}.dnsProvider`
              cannot contain a * character.
              Instead, set `security.acme.certs.${cert}.domain = "${cert}";`
              and remove the wildcard from the path.
            '';
          }
          (
            let
              exclusiveAttrs = {
                inherit (data)
                  dnsProvider
                  webroot
                  listenHTTP
                  s3Bucket
                  ;
              };
            in
            {
              assertion = lib.length (lib.filter (x: x != null) (builtins.attrValues exclusiveAttrs)) == 1;
              message = ''
                Exactly one of the options
                `security.acme.certs.${cert}.dnsProvider`,
                `security.acme.certs.${cert}.webroot`,
                `security.acme.certs.${cert}.listenHTTP` and
                `security.acme.certs.${cert}.s3Bucket`
                is required.
                Current values: ${(lib.generators.toPretty { } exclusiveAttrs)}.
              '';
            }
          )
          {
            assertion = lib.all (n: lib.hasSuffix "_FILE" n || lib.hasSuffix "_PATH" n) (
              lib.attrNames data.credentialFiles
            );

            message = ''
              Option `security.acme.certs.${cert}.credentialFiles` can only be
              used for variables suffixed by "_FILE" or "_PATH".
            '';
          }
          {
            assertion = (data.csr == null) == (data.csrKey == null);
            message = ''
              When passing a certificate signing request both `security.acme.certs.${cert}.csr` and `security.acme.certs.${cert}.csrKey` need to be set.
            '';
          }
        ]) cfg.certs
      ));

      users.users.acme = {
        uid = config.ids.uids.acme;
        homeDirectory = "/var/lib/acme";
        group = "acme";
        isSystemUser = true;
        description = "ACME certificate client";
      };

      users.groups.acme.gid = config.ids.gids.acme;

      environment.systemPackages = [ pkgs.lego ];

      systemd.services =
        let
          accountService =
            account: conf:
            let
              opts = lib.escapeShellArgs (
                [
                  "--path"
                  "."
                  "--accept-tos" # Checking the option is covered by the assertions
                  "--key-type"
                  conf.accountKeyType
                  "--server"
                  conf.server
                ]
                ++ lib.optionals (conf.email != null) [
                  "--email"
                  conf.email
                ]
              );
            in
            {
              after = [ "acme-setup.service" ];
              description = "Ensure ACME account ${account}";
              path = [ pkgs.lego ];
              serviceConfig = commonServiceConfig // {
                StateDirectory = [
                  "acme/.lego/accounts/${account}"
                ];
                BindPaths = [
                  "${accountDirRoot}${account}:/tmp/accounts"
                ];
              };
              script = ''
                ${lib.optionalString cfg.defaults.enableDebugLogs "set -x"}
                set -euo pipefail
                # Migrate the account directory, if it exists.
                if [ -n "$(find accounts -path '*/keys/*.key' -print -quit)" ]; then
                  printf 'Y\n' | lego migrate --account-only --path .
                fi
                if lego accounts list --path . | grep -qF "No accounts were found"; then
                  lego accounts register ${opts}
                fi
                # Ensure safer permissions on the account directory.
                chmod -R u=rwX,g=,o= accounts/.
              '';
            };

          orderRenewServices = lib.mapAttrs' (
            cert: conf: lib.nameValuePair "acme-order-renew-${cert}" conf.orderRenewService
          ) certConfigs;
          baseServices = lib.mapAttrs' (
            cert: conf: lib.nameValuePair "acme-${cert}" conf.baseService
          ) certConfigs;
          accountServices = lib.mapAttrs' (
            account: conf: lib.nameValuePair "acme-account-${account}" (accountService account conf)
          ) accounts;
        in
        {
          acme-setup = setupService;
        }
        // baseServices
        // orderRenewServices
        // accountServices;

      systemd.timers = lib.mapAttrs' (
        cert: conf: lib.nameValuePair "acme-renew-${cert}" conf.renewTimer
      ) certConfigs;

      systemd.targets = lib.mapAttrs' (
        cert: conf: lib.nameValuePair "acme-finished-${cert}" conf.finishedTarget
      ) certConfigs;

      tmpfiles.rules =
        map
          (dir: {
            type = "directory";
            path = dir;
            inherit user;
            group = "acme";
            mode = "0755";
          })
          (
            lib.concatMap (dir: [
              dir
              "${dir}/.well-known"
              "${dir}/.well-known/acme-challenge"
            ]) webroots
          );
    })
  ];
}
