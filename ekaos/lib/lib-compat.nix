# Backfills for lib functions newer NixOS modules rely on but the pinned
# corepkgs lib does not have yet. Each entry is only added when missing, so
# this becomes a no-op as lib catches up.
lib:

lib.extend (
  final: prev: {
    types =
      prev.types
      // lib.optionalAttrs (!prev.types ? externalPath) {
        # An absolute path outside the Nix store (e.g. a secret file).
        externalPath = prev.types.pathWith {
          absolute = true;
          inStore = false;
        };
      };
  }
)
