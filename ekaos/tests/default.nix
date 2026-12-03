# ekapkgs ekaos test suite
#
# Usage:
#   nix-build ekaos/tests -A pipewire
#   nix-build ekaos/tests -A alsa
#   nix-build ekaos/tests -A jack
#   nix-build ekaos/tests -A hyprland-sddm

{
  pkgs ? import ../../. { },
}:

{
  # PipeWire multimedia service test
  pipewire = pkgs.ekaosTest ./pipewire.nix;

  # ALSA sound system test
  alsa = pkgs.ekaosTest ./alsa.nix;

  # JACK Audio Connection Kit test
  jack = pkgs.ekaosTest ./jack.nix;

  # Hyprland session via SDDM autologin
  hyprland-sddm = pkgs.ekaosTest ./hyprland-sddm.nix;
}
