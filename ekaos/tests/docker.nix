# Docker test
#
# dockerd starts with the generated daemon.json, and values from
# `virtualisation.docker.daemon.settings` (including ones overriding the
# module's defaults) are in effect.

{ pkgs, ... }:

let
  ekapkgsModules = import ../modules/module-list.nix;
in

{
  name = "docker";

  meta = {
    description = "Test the Docker module (daemon.settings)";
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

        virtualisation.docker = {
          enable = true;
          daemon.settings = {
            # overrides the module's logDriver default (journald)
            log-driver = "json-file";
            log-opts.max-size = "10m";
            default-address-pools = [
              {
                base = "10.123.0.0/16";
                size = 24;
              }
            ];
          };
        };
      };
  };

  testScript = ''
    machine.start()
    machine.wait_for_unit("docker.service")
    machine.wait_until_succeeds("docker info")

    machine.succeed("grep -qF '\"log-driver\": \"json-file\"' /etc/docker/daemon.json")
    machine.succeed("docker info --format '{{.LoggingDriver}}' | grep -qx json-file")
    machine.succeed("docker info --format '{{.LiveRestoreEnabled}}' | grep -qx true")

    # default-address-pools is used for new networks
    machine.succeed("docker network create testnet")
    machine.succeed("docker network inspect testnet --format '{{(index .IPAM.Config 0).Subnet}}' | grep -q '^10\\.123\\.'")

    machine.shutdown()
  '';
}
