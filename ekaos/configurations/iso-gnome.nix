# GNOME graphical EkaOS installation ISO
#
# Build with:
#   nix-build ekaos/configurations/iso-gnome.nix
#
# The resulting ISO is at: result/iso/ekaos-gnome-*.iso
{
  system ? "x86_64-linux",
  pkgs ? import ../../. { inherit system; },
}:
let
  ekaos = import ../default.nix {
    inherit system pkgs;
    modules = [
      ../modules/installer/installation-cd-graphical-gnome.nix
      ../modules/installer/hardware-profile.nix
      {
        system.ekaos.version = "25.05";
        boot.kernelPackages = pkgs.linux.pkgs;
      }
    ];
  };
in
ekaos.config.system.build.isoImage
