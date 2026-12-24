# EkaOS system builder
#
# Evaluates an EkaOS system configuration (analogous to NixOS's
# `nixosSystem`) against the ekapkgs package set.
#
# Usage:
#
#   import ./ekaos {
#     system = "x86_64-linux";
#     configuration = ./configuration.nix;
#   }
#
# or, from a flake:
#
#   ekapkgs.lib.ekaosSystem {
#     system = "x86_64-linux";
#     modules = [ ./configuration.nix ];
#   };
{
  system ? "x86_64-linux",
  pkgs ? import ../. { inherit system; },
  lib ? pkgs.lib,
  configuration ? { },
  modules ? [ ],
  ...
}@args:

import ./eval-config.nix
  {
    inherit lib pkgs;
  }
  (
    {
      modules = modules ++ [ configuration ];
    }
    // builtins.removeAttrs args [
      "system"
      "pkgs"
      "lib"
      "configuration"
      "modules"
    ]
  )
