# Caddy reverse proxy test
#
# Caddy serves a plain-HTTP site (no ACME in the VM) that proxies to a
# local backend, runs as its static system user, and reloads cleanly.
# A second site uses a security.acme certificate (the placeholder one, as
# there is no ACME server in the VM) through useACMEHost, and reads a
# value from services.caddy.environmentFile.

{ pkgs, ... }:

let
  acmeHost = "tls.example.test";
  ekapkgsModules = import ../modules/module-list.nix;
in

{
  name = "caddy";

  meta = {
    description = "Test the Caddy reverse proxy module";
    timeout = 600;
  };

  nodes = {
    machine =
      { pkgs, ... }:
      {
        imports = ekapkgsModules;

        boot.kernelPackages = pkgs.linux.pkgs;
        boot.loader.systemd-boot.enable = true;
        virtualisation.enable = true;

        environment.systemPackages = [
          pkgs.curl
          pkgs.openssl
        ];

        networking.extraHosts = "127.0.0.1 ${acmeHost}";

        security.acme = {
          acceptTerms = true;
          defaults = {
            email = "admin@example.test";
            # Nothing listens here; only the placeholder certificate is used
            server = "https://127.0.0.1:1/directory";
          };
          certs.${acmeHost}.webroot = "/var/lib/acme/acme-challenge";
        };

        # A real deployment keeps this file outside the Nix store
        environment.etc."caddy-test.env".text = "CADDY_GREETING=hello-from-env";

        services.caddy = {
          enable = true;
          virtualHosts.proxy = {
            hostName = "http://localhost";
            reverseProxy = "127.0.0.1:8081";
          };
          virtualHosts.tls = {
            hostName = acmeHost;
            useACMEHost = acmeHost;
            extraConfig = "respond {$CADDY_GREETING}";
          };
          environmentFile = "/etc/caddy-test.env";
          extraConfig = ''
            http://localhost:8081 {
            	respond "hello from the backend"
            }
          '';
        };
      };
  };

  testScript = ''
    machine.start()
    machine.wait_for_unit("caddy.service")
    machine.wait_for_open_port(80)

    machine.succeed("curl -sf http://localhost/ | grep -q 'hello from the backend'")

    # Runs unprivileged with its static id
    machine.succeed("test \"$(stat -c %u /var/lib/caddy)\" = 239")
    machine.succeed("ps -o user= -C caddy | grep -qx caddy")

    # useACMEHost: served with the security.acme certificate, which caddy
    # (via its group) can read; environmentFile value substituted
    machine.wait_for_open_port(443)
    machine.succeed("stat -c %G /var/lib/acme/${acmeHost}/key.pem | grep -x caddy")
    machine.succeed("curl -sfk https://${acmeHost}/ | grep -x hello-from-env")
    machine.succeed(
        "echo | openssl s_client -connect 127.0.0.1:443 -servername ${acmeHost} 2>/dev/null"
        " | openssl x509 -noout -fingerprint -sha256 > /tmp/served"
    )
    machine.succeed(
        "openssl x509 -in /var/lib/acme/${acmeHost}/cert.pem -noout -fingerprint -sha256"
        " | cmp - /tmp/served"
    )
    machine.succeed("grep -q acme-${acmeHost}.service /etc/systemd/system/caddy.service")

    machine.succeed("systemctl reload caddy.service")
    machine.succeed("curl -sf http://localhost/ | grep -q 'hello from the backend'")

    machine.shutdown()
  '';
}
