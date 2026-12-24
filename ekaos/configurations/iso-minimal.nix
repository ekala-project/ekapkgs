# Minimal EkaOS installation ISO
#
# Only uses core modules (see installation-cd-minimal.nix), which makes it
# the cheapest end-to-end evaluation of an EkaOS system; CI evaluates it
# via ci/ekaos-eval.sh.
#
# Build with:
#   nix-build ekaos/configurations/iso-minimal.nix
#
# The resulting ISO is at: result/iso/ekaos-minimal-*.iso
{
  system ? "x86_64-linux",
  pkgs ? import ../../. { inherit system; },
}:
let
  ekaos = import ../default.nix {
    inherit system pkgs;
    modules = [
      ../modules/installer/installation-cd-minimal.nix
      {
        isoImage.edition = "minimal";
        isoImage.bootMenuLabel = "EkaOS Minimal Installer";

        system.ekaos.version = "25.05";
        boot.kernelPackages = pkgs.linux.pkgs;
      }
    ];
  };
in
ekaos.config.system.build.isoImage
