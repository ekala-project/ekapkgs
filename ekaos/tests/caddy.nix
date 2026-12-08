# Caddy reverse proxy test
#
# Caddy serves a plain-HTTP site (no ACME in the VM) that proxies to a
# local backend, runs as its static system user, and reloads cleanly.

{ pkgs, ... }:

let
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

        environment.systemPackages = [ pkgs.curl ];

        services.caddy = {
          enable = true;
          virtualHosts.proxy = {
            hostName = "http://localhost";
            reverseProxy = "127.0.0.1:8081";
          };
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

    machine.succeed("systemctl reload caddy.service")
    machine.succeed("curl -sf http://localhost/ | grep -q 'hello from the backend'")

    machine.shutdown()
  '';
}
