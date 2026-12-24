# Nginx web server / reverse proxy service module
#
# The virtual host, location and upstream options follow NixOS's
# services.nginx (nixos/modules/services/web-servers/nginx), including
# addSSL/onlySSL/forceSSL/rejectSSL, enableACME/useACMEHost/acmeRoot wired
# to security.acme, proxyWebsockets, return, basicAuth and upstreams.
#
# EkaOS differences:
#   - nginx runs through the cross-platform services.nginx interface; the
#     systemd unit is generated from services.nginx.systemd.
#   - Only a subset of NixOS's options exist: no statusPage, defaultListen,
#     proxyCachePath, uwsgi, QUIC/HTTP3, lua, additionalModules, streamConfig
#     or enableReload. The ekaos-only commonHttpConfig/httpConfig/appendConfig
#     and virtualHosts.<name>.index options are kept.
#   - virtualHosts.<name>.serverName defaults to the attribute name directly.
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.nginx;
  inherit (config.security.acme) certs;

  vhostsConfigs = attrValues virtualHosts;
  acmeEnabledVhosts = filter (
    vhostConfig: vhostConfig.enableACME || vhostConfig.useACMEHost != null
  ) vhostsConfigs;
  vhostCertNames = unique (map (hostOpts: hostOpts.certName) acmeEnabledVhosts);

  virtualHosts = mapAttrs (
    vhostName: vhostConfig:
    let
      inherit (vhostConfig) serverName;
      certName = if vhostConfig.useACMEHost != null then vhostConfig.useACMEHost else serverName;
    in
    vhostConfig
    // {
      inherit certName;
    }
    // (optionalAttrs (vhostConfig.enableACME || vhostConfig.useACMEHost != null) {
      sslCertificate = "${certs.${certName}.directory}/fullchain.pem";
      sslCertificateKey = "${certs.${certName}.directory}/key.pem";
      sslTrustedCertificate =
        if vhostConfig.sslTrustedCertificate != null then
          vhostConfig.sslTrustedCertificate
        else
          "${certs.${certName}.directory}/chain.pem";
    })
  ) cfg.virtualHosts;

  enableIPv6 = config.networking.enableIPv6;

  recommendedProxyConfig = pkgs.writeText "nginx-recommended-proxy_set_header-headers.conf" ''
    proxy_set_header        Host $host;
    proxy_set_header        X-Real-IP $remote_addr;
    proxy_set_header        X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header        X-Forwarded-Proto $scheme;
    proxy_set_header        X-Forwarded-Host $host;
    proxy_set_header        X-Forwarded-Server $hostname;
  '';

  defaultFastcgiParams = {
    SCRIPT_FILENAME = "$document_root$fastcgi_script_name";
    QUERY_STRING = "$query_string";
    REQUEST_METHOD = "$request_method";
    CONTENT_TYPE = "$content_type";
    CONTENT_LENGTH = "$content_length";

    SCRIPT_NAME = "$fastcgi_script_name";
    REQUEST_URI = "$request_uri";
    DOCUMENT_URI = "$document_uri";
    DOCUMENT_ROOT = "$document_root";
    SERVER_PROTOCOL = "$server_protocol";
    REQUEST_SCHEME = "$scheme";
    HTTPS = "$https if_not_empty";

    GATEWAY_INTERFACE = "CGI/1.1";
    SERVER_SOFTWARE = "nginx/$nginx_version";

    REMOTE_ADDR = "$remote_addr";
    REMOTE_PORT = "$remote_port";
    SERVER_ADDR = "$server_addr";
    SERVER_PORT = "$server_port";
    SERVER_NAME = "$server_name";

    REDIRECT_STATUS = "200";
  };

  toUpstreamParameter =
    key: value:
    if builtins.isBool value then lib.optionalString value key else "${key}=${toString value}";

  upstreamConfig = toString (
    flip mapAttrsToList cfg.upstreams (
      name: upstream: ''
        upstream ${name} {
          ${toString (
            flip mapAttrsToList upstream.servers (
              name: server: ''
                server ${name} ${concatStringsSep " " (mapAttrsToList toUpstreamParameter server)};
              ''
            )
          )}
          ${upstream.extraConfig}
        }
      ''
    )
  );

  mkBasicAuth =
    name: zone:
    optionalString (zone.basicAuthFile != null || zone.basicAuth != { }) (
      let
        auth_file =
          if zone.basicAuthFile != null then zone.basicAuthFile else mkHtpasswd name zone.basicAuth;
      in
      ''
        auth_basic secured;
        auth_basic_user_file ${auth_file};
      ''
    );
  mkHtpasswd =
    name: authDef:
    pkgs.writeText "${name}.htpasswd" (
      concatStringsSep "\n" (
        mapAttrsToList (user: password: ''
          ${user}:{PLAIN}${password}
        '') authDef
      )
    );

  # Options shared by virtual hosts and locations
  basicAuthOptions = {
    basicAuth = mkOption {
      type = types.attrsOf types.str;
      default = { };
      example = literalExpression ''
        {
          user = "password";
        };
      '';
      description = ''
        Basic Auth protection.

        WARNING: This is implemented to store the password in plain text in the
        Nix store.
      '';
    };

    basicAuthFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = "Basic Auth password file (htpasswd format).";
    };
  };

  locationOpts = {
    options = basicAuthOptions // {
      proxyPass = mkOption {
        type = types.nullOr types.str;
        default = null;
        example = "http://127.0.0.1:8080";
        description = ''
          Adds proxy_pass directive and sets recommended proxy headers if
          recommendedProxySettings is enabled.
        '';
      };

      proxyWebsockets = mkOption {
        type = types.bool;
        default = false;
        example = true;
        description = "Whether to support proxying websocket connections with HTTP/1.1.";
      };

      index = mkOption {
        type = types.nullOr types.str;
        default = null;
        example = "index.php index.html";
        description = "Adds index directive.";
      };

      tryFiles = mkOption {
        type = types.nullOr types.str;
        default = null;
        example = "$uri =404";
        description = "Adds try_files directive.";
      };

      root = mkOption {
        type = types.nullOr types.path;
        default = null;
        example = "/your/root/directory";
        description = "Root directory for requests.";
      };

      alias = mkOption {
        type = types.nullOr types.path;
        default = null;
        example = "/your/alias/directory";
        description = "Alias directory for requests.";
      };

      return = mkOption {
        type = types.nullOr (
          types.oneOf [
            types.str
            types.int
          ]
        );
        default = null;
        example = "301 http://example.com$request_uri";
        description = "Adds a return directive, for e.g. redirections.";
      };

      fastcgiParams = mkOption {
        type = types.attrsOf (types.either types.str types.path);
        default = { };
        description = ''
          FastCGI parameters to override. Unlike in the Nginx
          configuration file, overriding only some default parameters
          won't unset the default values for other parameters.
        '';
      };

      extraConfig = mkOption {
        type = types.lines;
        default = "";
        description = "These lines go to the end of the location verbatim.";
      };

      priority = mkOption {
        type = types.int;
        default = 1000;
        description = ''
          Order of this location block in relation to the others in the vhost.
          The semantics are the same as with `lib.mkOrder`. Smaller values have
          a greater priority.
        '';
      };

      recommendedProxySettings = mkOption {
        type = types.bool;
        default = cfg.recommendedProxySettings;
        defaultText = literalExpression "config.services.nginx.recommendedProxySettings";
        description = "Enable recommended proxy settings.";
      };
    };
  };

  vhostOpts =
    { name, ... }:
    {
      options = basicAuthOptions // {
        serverName = mkOption {
          type = types.str;
          default = name;
          defaultText = literalExpression "<name>";
          description = "Server name (domain) for this virtual host.";
        };

        serverAliases = mkOption {
          type = types.listOf types.str;
          default = [ ];
          example = [ "www.example.com" ];
          description = "Additional names of virtual hosts served by this virtual host configuration.";
        };

        listen = mkOption {
          type = types.listOf (
            types.submodule {
              options = {
                addr = mkOption {
                  type = types.str;
                  description = "Listen address.";
                };
                port = mkOption {
                  type = types.nullOr types.port;
                  default = null;
                  description = ''
                    Port number to listen on.
                    If unset and the listen address is not a socket then nginx defaults to 80.
                  '';
                };
                ssl = mkOption {
                  type = types.bool;
                  default = false;
                  description = "Whether this listener uses SSL.";
                };
                proxyProtocol = mkOption {
                  type = types.bool;
                  default = false;
                  description = "Enable PROXY protocol.";
                };
                extraParameters = mkOption {
                  type = types.listOf types.str;
                  default = [ ];
                  example = [
                    "backlog=1024"
                    "deferred"
                  ];
                  description = "Extra parameters of this listen directive.";
                };
              };
            }
          );
          default = [ ];
          example = [
            {
              addr = "195.154.1.1";
              port = 443;
              ssl = true;
            }
            {
              addr = "192.154.1.1";
              port = 80;
            }
          ];
          description = ''
            Listen addresses and ports for this virtual host.
            IPv6 addresses must be enclosed in square brackets.
            Note: this option overrides `addSSL` and `onlySSL`.

            If you only want to set the addresses manually and not
            the ports, take a look at `listenAddresses`.
          '';
        };

        listenAddresses = mkOption {
          type = types.listOf types.str;
          default = [ ];
          example = [
            "127.0.0.1"
            "[::1]"
          ];
          description = ''
            Listen addresses for this virtual host. Compared to `listen` this
            only sets the addresses and the ports are chosen automatically.
          '';
        };

        enableACME = mkOption {
          type = types.bool;
          default = false;
          description = ''
            Whether to ask Let's Encrypt to sign a certificate for this vhost.
            Alternately, you can use an existing certificate through {option}`useACMEHost`.
          '';
        };

        useACMEHost = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = ''
            A host of an existing Let's Encrypt certificate to use.
            *Note that this option does not create any certificates, nor it
            does add subdomains to existing ones; create them with
            {option}`security.acme.certs`.*
          '';
        };

        acmeRoot = mkOption {
          type = types.nullOr types.str;
          default = "/var/lib/acme/acme-challenge";
          description = ''
            Directory for the ACME challenge, which is **public**. Don't put certs or keys in here.
            Set to null to inherit from config.security.acme.
          '';
        };

        acmeFallbackHost = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = ''
            Host which to proxy requests to if ACME challenge is not found. Useful
            if you want multiple hosts to be able to verify the same domain name.

            With this option, you could request certificates for the present domain
            with an ACME client that is running on another host, which you would
            specify here.
          '';
        };

        addSSL = mkOption {
          type = types.bool;
          default = false;
          description = ''
            Whether to enable HTTPS in addition to plain HTTP. This will set defaults for
            `listen` to listen on all interfaces on the respective default
            ports (80, 443).
          '';
        };

        onlySSL = mkOption {
          type = types.bool;
          default = false;
          description = ''
            Whether to enable HTTPS and reject plain HTTP connections. This will set
            defaults for `listen` to listen on all interfaces on port 443.
          '';
        };

        forceSSL = mkOption {
          type = types.bool;
          default = false;
          description = ''
            Whether to add a separate nginx server block that redirects (defaults
            to 301, configurable with `redirectCode`) all plain HTTP traffic to
            HTTPS. This will set defaults for `listen` to listen on all interfaces
            on the respective default ports (80, 443), where the non-SSL listens
            are used for the redirect vhosts.
          '';
        };

        rejectSSL = mkOption {
          type = types.bool;
          default = false;
          description = ''
            Whether to listen for and reject all HTTPS connections to this vhost. Useful in
            [default](#opt-services.nginx.virtualHosts._name_.default)
            server blocks to avoid serving the certificate for another vhost.
          '';
        };

        kTLS = mkOption {
          type = types.bool;
          default = false;
          description = "Whether to enable kTLS support.";
        };

        sslCertificate = mkOption {
          type = types.nullOr types.path;
          default = null;
          example = "/var/host.cert";
          description = "Path to server SSL certificate.";
        };

        sslCertificateKey = mkOption {
          type = types.nullOr types.path;
          default = null;
          example = "/var/host.key";
          description = "Path to server SSL certificate key.";
        };

        sslTrustedCertificate = mkOption {
          type = types.nullOr types.path;
          default = null;
          example = literalExpression ''"''${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt"'';
          description = "Path to root SSL certificate for stapling and client certificates.";
        };

        http2 = mkOption {
          type = types.bool;
          default = true;
          description = "Whether to enable the HTTP/2 protocol on SSL listeners.";
        };

        reuseport = mkOption {
          type = types.bool;
          default = false;
          description = ''
            Create an individual listening socket.
            It is required to specify only once on one of the hosts.
          '';
        };

        default = mkOption {
          type = types.bool;
          default = false;
          description = ''
            Makes this vhost the default.
          '';
        };

        root = mkOption {
          type = types.nullOr types.path;
          default = null;
          example = "/var/www/html";
          description = "The path of the web root directory.";
        };

        index = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "index.html index.htm";
          description = "Index file(s) to serve for directory requests (EkaOS extension).";
        };

        globalRedirect = mkOption {
          type = types.nullOr types.str;
          default = null;
          example = "newserver.example.org";
          description = ''
            If set, all requests for this host are redirected (defaults to 301,
            configurable with `redirectCode`) to the given hostname.
          '';
        };

        redirectCode = mkOption {
          type = types.ints.between 300 399;
          default = 301;
          example = 308;
          description = ''
            HTTP status used by `globalRedirect` and `forceSSL`.
          '';
        };

        locations = mkOption {
          type = types.attrsOf (types.submodule locationOpts);
          default = { };
          example = literalExpression ''
            {
              "/" = {
                proxyPass = "http://localhost:3000";
              };
            };
          '';
          description = "Declarative location config";
        };

        extraConfig = mkOption {
          type = types.lines;
          default = "";
          description = "These lines go to the end of the vhost verbatim.";
        };
      };
    };

  mkLocations =
    locations:
    concatStringsSep "\n" (
      map (config: ''
        location ${config.location} {
          ${optionalString (config.proxyPass != null) "proxy_pass ${config.proxyPass};"}
          ${optionalString config.proxyWebsockets ''
            proxy_http_version 1.1;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection $connection_upgrade;
          ''}
          ${concatStringsSep "\n" (
            mapAttrsToList (n: v: ''fastcgi_param ${n} "${v}";'') (
              optionalAttrs (config.fastcgiParams != { }) (defaultFastcgiParams // config.fastcgiParams)
            )
          )}
          ${optionalString (config.index != null) "index ${config.index};"}
          ${optionalString (config.tryFiles != null) "try_files ${config.tryFiles};"}
          ${optionalString (config.root != null) "root ${config.root};"}
          ${optionalString (config.alias != null) "alias ${config.alias};"}
          ${optionalString (config.return != null) "return ${toString config.return};"}
          ${config.extraConfig}
          ${optionalString (
            config.proxyPass != null && config.recommendedProxySettings
          ) "include ${recommendedProxyConfig};"}
          ${mkBasicAuth "sublocation" config}
        }
      '') (sortProperties (mapAttrsToList (k: v: v // { location = k; }) locations))
    );

  vhosts = concatStringsSep "\n" (
    mapAttrsToList (
      vhostName: vhost:
      let
        onlySSL = vhost.onlySSL;
        hasSSL = onlySSL || vhost.addSSL || vhost.forceSSL;

        # If this vhost has SSL or is a SSL rejection host, enable a TLS
        # variant of each address; plain HTTP ones unless onlySSL.
        mkDefaultListenVhost =
          listenLines:
          optionals (hasSSL || vhost.rejectSSL) (
            map (
              listen:
              {
                port = cfg.defaultSSLListenPort;
                ssl = true;
              }
              // listen
            ) listenLines
          )
          ++ optionals (!onlySSL) (
            map (
              listen:
              {
                port = cfg.defaultHTTPListenPort;
                ssl = false;
              }
              // listen
            ) listenLines
          );

        defaultListen =
          if vhost.listen != [ ] then
            vhost.listen
          else
            let
              addrs = if vhost.listenAddresses != [ ] then vhost.listenAddresses else cfg.defaultListenAddresses;
            in
            mkDefaultListenVhost (map (addr: { inherit addr; }) addrs);

        hostListen = if vhost.forceSSL then filter (x: x.ssl) defaultListen else defaultListen;

        listenString =
          {
            addr,
            port,
            ssl,
            proxyProtocol ? false,
            extraParameters ? [ ],
            ...
          }:
          "listen ${addr}${optionalString (port != null) ":${toString port}"} "
          + optionalString ssl "ssl "
          + optionalString vhost.default "default_server "
          + optionalString (vhost.reuseport && !(hasPrefix "unix:" addr)) "reuseport "
          + optionalString proxyProtocol "proxy_protocol "
          + optionalString (extraParameters != [ ]) (concatStringsSep " " extraParameters)
          + ";";

        redirectListen = filter (x: !x.ssl) defaultListen;

        # The acme-challenge location doesn't need to be added if we are not using any automated
        # certificate provisioning and can also be omitted when we use a certificate obtained via a DNS-01 challenge
        acmeName = if vhost.useACMEHost != null then vhost.useACMEHost else vhost.serverName;
        acmeLocation =
          optionalString
            ((vhost.enableACME || vhost.useACMEHost != null) && certs.${acmeName}.dnsProvider == null)
            # Rule for legitimate ACME Challenge requests (like /.well-known/acme-challenge/xxxxxxxxx)
            # We use ^~ here, so that we don't check any regexes (which could
            # otherwise easily override this intended match accidentally).
            ''
              location ^~ /.well-known/acme-challenge/ {
                ${optionalString (vhost.acmeFallbackHost != null) "try_files $uri @acme-fallback;"}
                ${optionalString (vhost.acmeRoot != null) "root ${vhost.acmeRoot};"}
                auth_basic off;
                auth_request off;
              }
              ${optionalString (vhost.acmeFallbackHost != null) ''
                location @acme-fallback {
                  auth_basic off;
                  auth_request off;
                  proxy_pass http://${vhost.acmeFallbackHost};
                  proxy_set_header Host $host;
                }
              ''}
            '';
      in
      ''
        ${optionalString vhost.forceSSL ''
          server {
            ${concatMapStringsSep "\n" listenString redirectListen}

            server_name ${vhost.serverName} ${concatStringsSep " " vhost.serverAliases};

            location / {
              return ${toString vhost.redirectCode} https://$host$request_uri;
            }
            ${acmeLocation}
          }
        ''}

        server {
          ${concatMapStringsSep "\n" listenString hostListen}
          server_name ${vhost.serverName} ${concatStringsSep " " vhost.serverAliases};
          ${optionalString (hasSSL && vhost.http2) ''
            http2 on;
          ''}
          ${optionalString hasSSL ''
            ssl_certificate ${vhost.sslCertificate};
            ssl_certificate_key ${vhost.sslCertificateKey};
          ''}
          ${optionalString (hasSSL && vhost.sslTrustedCertificate != null) ''
            ssl_trusted_certificate ${vhost.sslTrustedCertificate};
          ''}
          ${optionalString vhost.rejectSSL ''
            ssl_reject_handshake on;
          ''}
          ${optionalString (hasSSL && vhost.kTLS) ''
            ssl_conf_command Options KTLS;
          ''}

          ${mkBasicAuth vhostName vhost}

          ${optionalString (vhost.root != null) "root ${vhost.root};"}
          ${optionalString (vhost.index != null) "index ${vhost.index};"}

          ${optionalString (vhost.globalRedirect != null) ''
            location / {
              return ${toString vhost.redirectCode} http${optionalString hasSSL "s"}://${vhost.globalRedirect}$request_uri;
            }
          ''}
          ${acmeLocation}
          ${mkLocations vhost.locations}

          ${vhost.extraConfig}
        }
      ''
    ) virtualHosts
  );

  # Full nginx.conf
  nginxConf = pkgs.writeText "nginx.conf" ''
    # Generated by ekaos nginx module
    daemon off;
    worker_processes ${toString cfg.workerProcesses};
    pid /run/nginx/nginx.pid;

    events {
      worker_connections ${toString cfg.workerConnections};
    }

    http {
      include ${cfg.package}/conf/mime.types;
      default_type application/octet-stream;

      sendfile on;
      keepalive_timeout 65;

      ${optionalString cfg.recommendedGzipSettings ''
        gzip on;
        gzip_vary on;
        gzip_proxied any;
        gzip_comp_level 6;
        gzip_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss text/javascript;
      ''}

      ${optionalString cfg.recommendedOptimisation ''
        tcp_nopush on;
        tcp_nodelay on;
        types_hash_max_size 2048;
        server_names_hash_bucket_size 128;
      ''}

      ${optionalString cfg.recommendedTlsSettings ''
        ssl_protocols TLSv1.2 TLSv1.3;
        ssl_ciphers ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384;
        ssl_prefer_server_ciphers off;
        ssl_session_timeout 1d;
        ssl_session_cache shared:SSL:10m;
        ssl_session_tickets off;
      ''}

      ${optionalString cfg.recommendedProxySettings ''
        proxy_redirect          off;
        proxy_connect_timeout   ${cfg.proxyTimeout};
        proxy_send_timeout      ${cfg.proxyTimeout};
        proxy_read_timeout      ${cfg.proxyTimeout};
        include ${recommendedProxyConfig};
      ''}

      # $connection_upgrade is used for websocket proxying
      map $http_upgrade $connection_upgrade {
          default upgrade;
          '''      close;
      }
      client_max_body_size ${cfg.clientMaxBodySize};

      server_tokens ${if cfg.serverTokens then "on" else "off"};

      access_log /var/log/nginx/access.log;
      error_log /var/log/nginx/error.log;

      ${cfg.commonHttpConfig}

      ${upstreamConfig}

      ${vhosts}

      ${cfg.httpConfig}
    }

    ${cfg.appendConfig}
  '';

in

{
  options = {
    services.nginx = {
      enable = mkOption {
        type = types.bool;
        default = false;
        description = "Whether to enable the nginx web server.";
      };

      package = mkOption {
        type = types.package;
        default = pkgs.nginx or (throw "nginx package not available in ekapkgs");
        defaultText = literalExpression "pkgs.nginx";
        description = "The nginx package to use.";
      };

      description = mkOption {
        type = types.str;
        default = "Nginx Web Server";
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
        default = "nginx";
        description = "User to run nginx worker processes as.";
      };

      group = mkOption {
        type = types.str;
        default = "nginx";
        description = "Group to run nginx worker processes as.";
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

      ports = mkOption {
        type = types.attrsOf (
          types.submodule (import ../../../../services/lib/types.nix { inherit lib; }).portContract
        );
        default = { };
        description = "Port contracts for this service.";
      };

      workerProcesses = mkOption {
        type = types.either types.int (types.enum [ "auto" ]);
        default = "auto";
        description = "Number of nginx worker processes.";
      };

      workerConnections = mkOption {
        type = types.int;
        default = 1024;
        description = "Maximum number of simultaneous connections per worker.";
      };

      defaultListenAddresses = mkOption {
        type = types.listOf types.str;
        default = [ "0.0.0.0" ] ++ optional enableIPv6 "[::0]";
        defaultText = literalExpression ''[ "0.0.0.0" ] ++ lib.optional config.networking.enableIPv6 "[::0]"'';
        example = literalExpression ''[ "10.0.0.12" "[2002:a00:1::]" ]'';
        description = ''
          If vhosts do not specify listenAddresses, use these addresses by default.
        '';
      };

      defaultHTTPListenPort = mkOption {
        type = types.port;
        default = 80;
        example = 8080;
        description = "If vhosts do not specify listen.port, use these ports for HTTP by default.";
      };

      defaultSSLListenPort = mkOption {
        type = types.port;
        default = 443;
        example = 8443;
        description = "If vhosts do not specify listen.port, use these ports for SSL by default.";
      };

      virtualHosts = mkOption {
        type = types.attrsOf (types.submodule vhostOpts);
        default = { };
        description = "Declarative vhost config.";
        example = literalExpression ''
          {
            "hydra.example.com" = {
              forceSSL = true;
              enableACME = true;
              locations."/" = {
                proxyPass = "http://localhost:3000";
              };
            };
          }
        '';
      };

      upstreams = mkOption {
        type = types.attrsOf (
          types.submodule {
            options = {
              servers = mkOption {
                type = types.attrsOf (
                  types.submodule {
                    freeformType = types.attrsOf (
                      types.oneOf [
                        types.bool
                        types.int
                        types.str
                      ]
                    );
                    options = {
                      backup = mkOption {
                        type = types.bool;
                        default = false;
                        description = ''
                          Marks the server as a backup server. It will be passed
                          requests when the primary servers are unavailable.
                        '';
                      };
                    };
                  }
                );
                default = { };
                description = ''
                  Defines the address and other parameters of the upstream servers.
                  See [the documentation](https://nginx.org/en/docs/http/ngx_http_upstream_module.html#server)
                  for the available parameters.
                '';
              };
              extraConfig = mkOption {
                type = types.lines;
                default = "";
                description = "These lines go to the end of the upstream verbatim.";
              };
            };
          }
        );
        default = { };
        example = {
          "backend" = {
            servers = {
              "backend1.example.com:8080" = {
                weight = 5;
              };
              "backend2.example.com" = {
                max_fails = 3;
              };
              "backup1.example.com" = {
                backup = true;
              };
            };
          };
        };
        description = "Defines a group of servers to use as proxy target.";
      };

      recommendedGzipSettings = mkOption {
        type = types.bool;
        default = false;
        description = "Enable recommended gzip compression settings.";
      };

      recommendedOptimisation = mkOption {
        type = types.bool;
        default = false;
        description = "Enable recommended performance optimisations.";
      };

      recommendedProxySettings = mkOption {
        type = types.bool;
        default = false;
        description = ''
          Whether to enable recommended proxy settings if a vhost does not specify the option manually.
        '';
      };

      proxyTimeout = mkOption {
        type = types.str;
        default = "60s";
        example = "20s";
        description = "Change the proxy related timeouts in recommendedProxySettings.";
      };

      recommendedTlsSettings = mkOption {
        type = types.bool;
        default = false;
        description = "Enable recommended TLS/SSL settings.";
      };

      clientMaxBodySize = mkOption {
        type = types.str;
        default = "10m";
        description = "Set nginx global client_max_body_size.";
      };

      serverTokens = mkOption {
        type = types.bool;
        default = false;
        description = "Show nginx version in headers and error pages.";
      };

      commonHttpConfig = mkOption {
        type = types.lines;
        default = "";
        description = "Configuration lines added to the http block before server blocks.";
      };

      httpConfig = mkOption {
        type = types.lines;
        default = "";
        description = "Configuration lines added to the http block after server blocks.";
      };

      appendConfig = mkOption {
        type = types.lines;
        default = "";
        description = "Configuration lines added after the http block (for stream, mail, etc.).";
      };
    };
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = all (
          host:
          count id [
            host.addSSL
            host.onlySSL
            host.forceSSL
            host.rejectSSL
          ] <= 1
        ) vhostsConfigs;
        message = ''
          Options services.nginx.virtualHosts.<name>.addSSL,
          services.nginx.virtualHosts.<name>.onlySSL,
          services.nginx.virtualHosts.<name>.forceSSL and
          services.nginx.virtualHosts.<name>.rejectSSL are mutually exclusive.
        '';
      }
      {
        assertion = all (host: !(host.enableACME && host.useACMEHost != null)) vhostsConfigs;
        message = ''
          Options services.nginx.virtualHosts.<name>.enableACME and
          services.nginx.virtualHosts.<name>.useACMEHost are mutually exclusive.
        '';
      }
      {
        assertion = all (
          host:
          (host.onlySSL || host.addSSL || host.forceSSL)
          -> (host.sslCertificate != null && host.sslCertificateKey != null)
        ) vhostsConfigs;
        message = ''
          A services.nginx virtual host with addSSL, onlySSL or forceSSL needs
          enableACME, useACMEHost, or sslCertificate and sslCertificateKey.
        '';
      }
      {
        assertion = all (
          host:
          host.enableACME
          -> (
            if host.listen != [ ] then
              any (l: !l.proxyProtocol) host.listen
            else
              host.listenAddresses != [ ] || cfg.defaultListenAddresses != [ ]
          )
        ) vhostsConfigs;
        message = ''
          services.nginx.virtualHosts.<name>.enableACME requires a HTTP listener
          to answer to ACME requests.
        '';
      }
    ]
    ++ map (certName: {
      assertion =
        let
          cert = certs.${certName};
        in
        cert.group == cfg.group || elem cfg.user (config.users.groups.${cert.group}.members or [ ]);
      message = ''
        Certificate ${certName} (group=${certs.${certName}.group}) must be readable by
        the nginx workers (user=${cfg.user} group=${cfg.group}).
      '';
    }) vhostCertNames;

    services.nginx = {
      command = "${cfg.package}/bin/nginx";
      args = [
        "-c"
        "${nginxConf}"
      ];
      restartPolicy = "always";
      systemd = {
        # Start with the (self-signed) baseline certificates in place, and
        # before the real ACME orders, which may need the HTTP-01 webroot.
        wants = map (certName: "acme-${certName}.service") vhostCertNames;
        after = [ "network.target" ] ++ map (certName: "acme-${certName}.service") vhostCertNames;
        before = map (certName: "acme-order-renew-${certName}.service") vhostCertNames;
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          # nginx runs as cfg.user throughout, as in NixOS
          AmbientCapabilities = [
            "CAP_NET_BIND_SERVICE"
            "CAP_SYS_RESOURCE"
          ];
          CapabilityBoundingSet = [
            "CAP_NET_BIND_SERVICE"
            "CAP_SYS_RESOURCE"
          ];
          ExecReload = [
            "${cfg.package}/bin/nginx -c ${nginxConf} -t"
            "${pkgs.coreutils}/bin/kill -HUP $MAINPID"
          ];
        };
      };
    };

    security.acme.certs =
      let
        # Here are two cases:
        # - when no `useACMEHost` is set, the `serverName` acme certificate is the primary name and we need to configure it
        # - when `useACMEHost` is set, this is also the primary name and we only need to configure the reloadServices property
        acmePairs =
          map (
            vhostConfig:
            let
              hasRoot = vhostConfig.acmeRoot != null;
            in
            nameValuePair vhostConfig.serverName {
              reloadServices = [ "nginx.service" ];
              group = mkDefault cfg.group;
              # if acmeRoot is null inherit config.security.acme
              # Since config.security.acme.certs.<cert>.webroot's own default value
              # should take precedence set priority higher than mkOptionDefault
              webroot = mkOverride (if hasRoot then 1000 else 2000) vhostConfig.acmeRoot;
              # Also nudge dnsProvider to null in case it is inherited
              dnsProvider = mkOverride (if hasRoot then 1000 else 2000) null;
              extraDomainNames = vhostConfig.serverAliases;
            }
          ) (filter (vhostConfig: vhostConfig.useACMEHost == null) acmeEnabledVhosts)
          ++ map (
            vhostConfig:
            nameValuePair vhostConfig.useACMEHost {
              reloadServices = [ "nginx.service" ];
            }
          ) (filter (vhostConfig: vhostConfig.useACMEHost != null) acmeEnabledVhosts);
      in
      listToAttrs acmePairs;

    # Create nginx user/group
    users.users.nginx = {
      uid = 60;
      group = "nginx";
      description = "Nginx web server";
      isSystemUser = true;
      homeDirectory = "/var/lib/nginx";
    };

    users.groups.nginx = {
      gid = 60;
    };

    # Port contracts for HTTP/HTTPS
    services.nginx.ports = {
      http = {
        port = 80;
        protocol = "tcp";
        transport = "tcp";
        internal = false;
        openFirewall = true;
      };
      https = {
        port = 443;
        protocol = "tcp";
        transport = "tcp";
        internal = false;
        openFirewall = true;
      };
    };

    environment.etc."nginx/nginx.conf".source = nginxConf;
    environment.systemPackages = [ cfg.package ];

    system.activationScripts.nginx = stringAfter [ "etc" "users" ] ''
      mkdir -p /var/log/nginx
      mkdir -p /var/lib/nginx
      mkdir -p /run/nginx
      chown nginx:nginx /var/log/nginx /var/lib/nginx /run/nginx
    '';
  };
}
