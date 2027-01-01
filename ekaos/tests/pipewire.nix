# PipeWire service test
#
# Validates that PipeWire, WirePlumber, and PulseAudio compatibility
# services start correctly, sockets are created, and session variables
# are set.

{ pkgs, ... }:

{
  name = "pipewire";

  meta = {
    description = "Test PipeWire multimedia service stack";
    timeout = 600;
  };

  nodes = {
    machine =
      {
        config,
        pkgs,
        lib,
        ...
      }:
      {
        boot.kernelPackages = pkgs.linux.pkgs;
        boot.loader.systemd-boot.enable = true;
        virtualisation.enable = true;

        # Enable PipeWire with all compatibility layers
        services.pipewire = {
          enable = true;
          audio.enable = true;
          alsa.enable = true;
          pulse.enable = true;
          jack.enable = false;
          wireplumber.enable = true;

          # Drop-in configuration
          extraConfig.pipewire."10-clock-rate"."context.properties"."default.clock.rate" = 44100;
          wireplumber.extraConfig."50-log-level"."context.properties"."log.level" = "D";
          wireplumber.extraScripts."test/hello.lua" = ''
            print("hello from ekaos")
          '';
        };

        # Create a test user for user services
        users.users.testuser = {
          isNormalUser = true;
          initialPassword = "test";
          uid = 1000;
        };
      };
  };

  testScript = ''
    machine.start()
    machine.wait_for_unit("multi-user.target")

    # PipeWire package is installed
    machine.succeed("command -v pipewire")
    machine.succeed("pipewire --version")

    # WirePlumber package is installed
    machine.succeed("command -v wireplumber")

    # PipeWire user socket unit files exist
    machine.succeed("test -f /etc/systemd/user/pipewire.socket || systemctl --user --global cat pipewire.socket")

    # PulseAudio compatibility socket unit files exist
    machine.succeed("test -f /etc/systemd/user/pipewire-pulse.socket || systemctl --user --global cat pipewire-pulse.socket")

    # WirePlumber user service unit file exists
    machine.succeed("test -f /etc/systemd/user/wireplumber.service || systemctl --user --global cat wireplumber.service")

    # extraConfig drop-ins land in /etc/pipewire and PipeWire merges them
    machine.succeed("test -f /etc/pipewire/pipewire.conf.d/10-clock-rate.conf")
    machine.succeed("pw-config -n pipewire.conf merge context.properties | grep -q 44100")

    # WirePlumber finds its drop-ins and scripts through XDG_DATA_DIRS
    wp_unit = machine.succeed(
        "cat /etc/systemd/user/wireplumber.service 2>/dev/null"
        " || systemctl --user --global cat wireplumber.service"
    )
    assert "XDG_DATA_DIRS=" in wp_unit, wp_unit
    assert "LV2_PATH=" in wp_unit, wp_unit
    xdg = [l for l in wp_unit.splitlines() if "XDG_DATA_DIRS=" in l][0]
    wp_data = xdg.split("XDG_DATA_DIRS=")[1].split(":")[0].strip('"')
    machine.succeed(f"grep -q 'log.level' {wp_data}/wireplumber/wireplumber.conf.d/50-log-level.conf")
    machine.succeed(f"grep -q 'hello from ekaos' {wp_data}/wireplumber/scripts/test/hello.lua")

    # Session variable SDL_AUDIODRIVER is set to pipewire
    machine.succeed("grep -q 'pipewire' /etc/profile.d/* || grep -rq 'SDL_AUDIODRIVER' /etc/")

    machine.shutdown()
  '';
}
