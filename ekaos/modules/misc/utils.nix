# Provides the `utils` module argument NixOS modules expect
# (escapeSystemdPath, escapeSystemdExecArgs, genJqSecretsReplacementSnippet,
# removePackagesByName, pam.autoOrderRules, ...). See ekaos/lib/utils.nix.
{
  config,
  lib,
  pkgs,
  ...
}:

{
  _module.args.utils = import ../../lib/utils.nix { inherit lib config pkgs; };
}
