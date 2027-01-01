# Transmission BitTorrent daemon test
#
# settings.json is rendered at start with a root-only credentialsFile merged
# in, the download/incomplete/watch directories are created with
# downloadDirPermissions, and the RPC interface enforces the credentials.

{ pkgs, ... }:

let
  ekapkgsModules = import ../modules/module-list.nix;
in

{
  name = "transmission";

  meta = {
    description = "Test the Transmission BitTorrent daemon module";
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

        # Root-only secret, not readable by the transmission user
        tmpfiles.rules = [
          {
            type = "directory";
            path = "/var/lib/secrets";
            mode = "0700";
          }
          {
            type = "file";
            path = "/var/lib/secrets/transmission.json";
            mode = "0600";
            content = ''{"rpc-authentication-required": true, "rpc-username": "alice", "rpc-password": "s3cret"}'';
          }
        ];

        services.transmission = {
          enable = true;
          credentialsFile = "/var/lib/secrets/transmission.json";
          downloadDirPermissions = "0775";
          openRPCPort = true;
          settings.extraSettings = {
            download-dir = "/srv/torrents";
            watch-dir-enabled = true;
            watch-dir = "/srv/torrents/watch";
          };
        };
      };
  };

  testScript = ''
    machine.start()
    machine.wait_for_unit("transmission.service")
    machine.wait_for_open_port(9091)

    # Directories derived from the effective settings, with the requested mode
    for d in ["/srv/torrents", "/srv/torrents/watch", "/var/lib/transmission/.incomplete"]:
        machine.succeed(f"test \"$(stat -c '%a %U' {d})\" = '775 transmission'")

    # settings.json carries the merged credentials and is private to the user
    machine.succeed("test \"$(stat -c '%a %U' /var/lib/transmission/settings.json)\" = '600 transmission'")
    machine.succeed("grep -q '\"rpc-username\": *\"alice\"' /var/lib/transmission/settings.json")

    # RPC enforces the credentials: 401 without, 409 (session id handshake) with
    machine.succeed("test \"$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:9091/transmission/rpc)\" = 401")
    machine.succeed("test \"$(curl -s -o /dev/null -w '%{http_code}' -u alice:s3cret http://127.0.0.1:9091/transmission/rpc)\" = 409")

    # Settings are regenerated on restart (transmission rewrites the file on exit)
    machine.succeed("systemctl restart transmission.service")
    machine.wait_for_open_port(9091)
    machine.succeed("test \"$(curl -s -o /dev/null -w '%{http_code}' -u alice:s3cret http://127.0.0.1:9091/transmission/rpc)\" = 409")

    machine.shutdown()
  '';
}
