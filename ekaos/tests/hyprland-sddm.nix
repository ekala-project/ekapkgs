# Hyprland + SDDM test
#
# Boots a VM with a virtio-gpu (no 3D, so Mesa falls back to software
# rendering), lets SDDM autologin a test user into the Hyprland Wayland
# session, and checks the compositor is running and answering hyprctl.

{ pkgs, ... }:

let
  ekapkgsModules = import ../modules/module-list.nix;
  uid = 1000;
in

{
  name = "hyprland-sddm";

  meta = {
    description = "Test SDDM autologin into a Hyprland session";
    timeout = 1800;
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
        imports = ekapkgsModules;

        boot.kernelPackages = pkgs.linux.pkgs;
        boot.loader.systemd-boot.enable = true;
        boot.kernelModules = [ "virtio_gpu" ];

        virtualisation = {
          enable = true;
          memorySize = 3072;
          cores = 2;
          # Replace the default VGA adapter with a 2D virtio-gpu; there is
          # no virgl, so Mesa uses its software (llvmpipe) driver.
          qemuOptions = ''
            QEMU_OPTS+=(-vga none -device virtio-gpu-pci)
          '';
        };

        # EkaOS has no hardware.graphics module yet; expose Mesa's DRI, GBM
        # and EGL vendor files where libglvnd and libgbm look for them.
        tmpfiles.rules = [
          {
            type = "symlink";
            path = "/run/opengl-driver";
            target = "${pkgs.mesa}";
          }
        ];

        services.hyprland.enable = true;

        services.sddm.enable = true;

        # The sddm module does not render /etc/sddm.conf from its settings
        # yet, so write the autologin config directly.
        environment.etc."sddm.conf".text = ''
          [General]
          DisplayServer=wayland

          [Autologin]
          User=testuser
          Session=hyprland.desktop
        '';

        # The module's default sddm-autologin stack requires a password via
        # pam_unix, which can never succeed for autologin. Use a minimal
        # autologin stack here until the module ships a proper one.
        security.pam.services.sddm-autologin.text = lib.mkForce ''
          auth      requisite   pam_nologin.so
          auth      required    pam_permit.so
          account   required    pam_unix.so
          password  required    pam_deny.so
          session   required    pam_unix.so
          session   required    pam_limits.so
          session   optional    ${config.systemd.package}/lib/security/pam_systemd.so
        '';

        users.users.testuser = {
          isNormalUser = true;
          initialPassword = "test";
          inherit uid;
        };
      };
  };

  testScript = ''
    machine.start()
    machine.wait_for_unit("multi-user.target")

    with subtest("SDDM is running"):
        machine.wait_for_unit("sddm.service")

    with subtest("Hyprland runs as the autologin user"):
        try:
            machine.wait_until_succeeds("pgrep -u testuser -x Hyprland", timeout=300)
        finally:
            machine.execute("journalctl -b --no-pager -u sddm.service | tail -n 80", check_return=False)
            machine.execute("loginctl list-sessions --no-pager", check_return=False)
            machine.execute("ls -la /dev/dri /run/opengl-driver/ 2>&1", check_return=False)
            machine.execute("tail -n 60 /home/testuser/.local/share/sddm/wayland-session.log", check_return=False)
            machine.execute("tail -n 60 /run/user/${toString uid}/hypr/*/hyprland.log", check_return=False)

    with subtest("Wayland socket exists"):
        machine.wait_until_succeeds(
            "ls /run/user/${toString uid}/wayland-* | grep -v lock", timeout=120
        )

    with subtest("hyprctl responds"):
        sig = machine.wait_until_succeeds(
            "ls /run/user/${toString uid}/hypr/ | head -n1 | grep .", timeout=120
        ).strip()
        env = (
            "XDG_RUNTIME_DIR=/run/user/${toString uid} "
            f"HYPRLAND_INSTANCE_SIGNATURE={sig}"
        )
        machine.wait_until_succeeds(
            f"runuser -u testuser -- env {env} hyprctl version", timeout=60
        )
        out = machine.succeed(f"runuser -u testuser -- env {env} hyprctl monitors")
        assert "Monitor" in out, f"no monitor reported: {out!r}"

    machine.shutdown()
  '';
}
