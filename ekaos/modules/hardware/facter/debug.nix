# Compare the system with and without facter's hardware auto-configuration
{
  lib,
  pkgs,
  config,
  extendModules,
  ...
}:
let
  noFacter = config.system.build.noFacter.config.system.build.toplevel;

  # A script running `cmd` on the closures without and with facter
  mkDiff =
    name: tool: cmd:
    pkgs.writeShellScriptBin name ''
      export PATH=${
        lib.makeBinPath [
          config.nix.package
          tool
        ]
      }:$PATH
      exec ${cmd} ${noFacter} ${config.system.build.toplevel} "$@"
    '';
in
{
  options = {
    system.build.noFacter = lib.mkOption {
      type = lib.types.unspecified;
      description = "A version of the system closure with facter disabled";
    };

    hardware.facter.debug = {
      nvd = lib.mkOption {
        type = lib.types.package;
        description = ''
          A shell application which will produce an nvd diff of the system closure with and without facter enabled.
        '';
      };
      nix-diff = lib.mkOption {
        type = lib.types.package;
        description = ''
          A shell application which will produce a nix-diff of the system closure with and without facter enabled.
        '';
      };
    };
  };

  config = {
    system.build.noFacter = extendModules {
      modules = [
        {
          # ekaos takes the platform from pkgs rather than the report, so
          # facter is disabled outright
          hardware.facter.report = lib.mkForce { };
          hardware.facter.enable = lib.mkForce false;
        }
      ];
    };

    hardware.facter.debug = {
      nvd = mkDiff "facter-nvd-diff" pkgs.nvd "nvd diff";
      nix-diff = mkDiff "facter-nix-diff" pkgs.nix-diff "nix-diff";
    };
  };
}
