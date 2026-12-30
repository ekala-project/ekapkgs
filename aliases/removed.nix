# Packages removed from ekapkgs.
#
# Each entry maps the removed attribute name to the reason (with the removal
# date), so that users get a clear error instead of "attribute missing".
# Keep entries sorted alphabetically. Packages removed from a nested scope
# (e.g. python3Packages) go in a removed.nix belonging to that scope instead.
lib: final: prev:
let
  removed =
    name: reason:
    if prev ? ${name} then
      abort "Removed package ${name} is still defined; drop it from aliases/removed.nix"
    else
      throw "'${name}' has been removed from ekapkgs: ${reason}";
in
lib.mapAttrs removed {
  lsh = "upstream removed the public source repository (2026-12-30)";
}
