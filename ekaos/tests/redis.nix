# Redis test
#
# The default instance and named `services.redis.servers` instances run side
# by side with separate data/runtime directories, and secrets from
# `requirePassFile` are injected into the runtime config.

{ pkgs, ... }:

let
  ekapkgsModules = import ../modules/module-list.nix;
in

{
  name = "redis";

  meta = {
    description = "Test the Redis module (default instance and named servers)";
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

        environment.etc."redis-queue-password".text = "hunter2";

        services.redis = {
          enable = true;
          servers = {
            # unix socket only
            cache.enable = true;
            queue = {
              enable = true;
              settings = {
                port = 6380;
                requirePassFile = "/etc/redis-queue-password";
              };
            };
          };
        };
      };
  };

  testScript = ''
    machine.start()
    for unit in ["redis.service", "redis-cache.service", "redis-queue.service"]:
        machine.wait_for_unit(unit)

    # default instance on TCP 6379
    machine.wait_until_succeeds("redis-cli -p 6379 ping | grep -qx PONG")

    # named server: unix socket only, own data dir
    machine.wait_until_succeeds("redis-cli -s /run/redis-cache/redis.sock ping | grep -qx PONG")
    machine.succeed("redis-cli -s /run/redis-cache/redis.sock config get dir | grep -qx /var/lib/redis-cache")

    # named server on TCP with a password from a file
    machine.wait_until_succeeds("redis-cli -p 6380 -a hunter2 --no-auth-warning ping | grep -qx PONG")
    machine.succeed("redis-cli -p 6380 ping | grep -q NOAUTH")

    # instances are independent
    machine.succeed("redis-cli -p 6379 set k default")
    machine.succeed("redis-cli -s /run/redis-cache/redis.sock set k cache")
    machine.succeed("redis-cli -p 6379 get k | grep -qx default")

    machine.shutdown()
  '';
}
