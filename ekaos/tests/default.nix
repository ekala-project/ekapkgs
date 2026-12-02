# ekapkgs ekaos test suite
#
# Usage:
#   nix-build ekaos/tests -A pipewire
#   nix-build ekaos/tests -A alsa
#   nix-build ekaos/tests -A jack
#   nix-build ekaos/tests -A caddy
#   nix-build ekaos/tests -A ekapkgs-serve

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

  # Caddy reverse proxy
  caddy = pkgs.ekaosTest ./caddy.nix;

  # ekapkgs-serve binary cache behind Caddy
  ekapkgs-serve = pkgs.ekaosTest ./ekapkgs-serve.nix;
}
