# ekapkgs-serve binary cache test
#
# The server runs with a generated signing key and castore storage behind
# Caddy (h2c upstream). Checks the cache answers through the proxy, mints
# a push token with the admin token, accepts an upload with it, refuses
# one without, and serves the narinfo signed with its own key.

{ pkgs, ... }:

let
  ekapkgsModules = import ../modules/module-list.nix;
  # Test-only value
  adminToken = "test-admin-token";
in

{
  name = "ekapkgs-serve";

  meta = {
    description = "Test the ekapkgs-serve module behind Caddy";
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
          pkgs.jq
        ];

        services.ekapkgs-serve = {
          enable = true;
          environmentFile = "/etc/ekapkgs-serve-test.env";
          settings.storage = {
            backend = "castore";
            path = "/var/lib/ekapkgs-serve/castore";
            gc.max_size = "1GiB";
          };
        };

        environment.etc."ekapkgs-serve-test.env".text = ''
          EKAPKGS_ADMIN_TOKEN=${adminToken}
        '';

        services.caddy = {
          enable = true;
          virtualHosts.cache = {
            hostName = "http://localhost";
            reverseProxy = "h2c://127.0.0.1:8080";
          };
        };
      };
  };

  testScript = ''
    machine.start()
    machine.wait_for_unit("ekapkgs-serve.service")
    machine.wait_for_unit("caddy.service")
    machine.wait_for_open_port(8080)
    machine.wait_for_open_port(80)

    machine.succeed("test -s /var/lib/ekapkgs-serve-keys/secret.key")
    machine.succeed("test \"$(stat -c %u /var/lib/ekapkgs-serve)\" = 950")
    machine.succeed("curl -sf http://localhost/nix-cache-info | grep -q StoreDir")

    token = machine.succeed(
        "curl -sf -X POST -H 'Authorization: Bearer ${adminToken}'"
        " -d '{\"name\":\"test\"}' http://localhost/api/v1/tokens | jq -er .token"
    ).strip()

    path = machine.succeed("echo payload > /tmp/payload && nix-store --add /tmp/payload").strip()
    machine.succeed(
        "nix --extra-experimental-features nix-command copy"
        f" --to 'file:///tmp/push?compression=none' {path}"
    )
    machine.fail("cd /tmp/push && curl -sf -X PUT --data-binary @$(ls *.narinfo) http://localhost/$(ls *.narinfo)")
    machine.succeed(
        "cd /tmp/push"
        f" && for f in nar/*.nar *.narinfo; do curl -sf -X PUT -H 'Authorization: Bearer {token}'"
        " --data-binary @$f http://localhost/$f; done"
    )

    hash = path.removeprefix("/nix/store/").split("-")[0]
    key_name = machine.succeed("cut -d: -f1 /var/lib/ekapkgs-serve-keys/secret.key").strip()
    machine.succeed(f"curl -sf http://localhost/{hash}.narinfo | grep -q '^Sig: {key_name}:'")

    machine.shutdown()
  '';
}
