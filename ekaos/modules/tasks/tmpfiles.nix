# Cross-platform declarative file state management.
#
# EkaOS has no systemd.tmpfiles namespace: `tmpfiles.rules` are structured
# and service-manager agnostic, and `tmpfiles.packages` ships tmpfiles.d
# snippets from packages. On systemd both end up in /etc/tmpfiles.d; other
# service managers run the rules as shell during activation.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib)
    literalExpression
    mkIf
    mkMerge
    mkOption
    stringAfter
    types
    ;

  tmpfilesOpts = import ../../../services/lib/tmpfiles-options.nix { inherit lib; };
  shellTranslate = import ../../../services/lib/tmpfiles-shell-translate.nix { inherit lib pkgs; };
  systemdTranslate = import ../../../services/lib/tmpfiles-systemd-translate.nix {
    inherit lib pkgs;
  };

  cfg = config.tmpfiles;
  onSystemd = config.serviceManager.systemd.enable or false;

  # Every package's lib/tmpfiles.d/*.conf plus the rendered rules, merged at
  # build time (later packages win on name clashes, like /etc overriding
  # /usr/lib in systemd's own lookup).
  tmpfilesDir = pkgs.runCommand "tmpfiles.d" { preferLocalBuild = true; } ''
    mkdir -p $out
    for pkg in ${lib.escapeShellArgs cfg.packages}; do
      for conf in "$pkg"/lib/tmpfiles.d/*.conf; do
        [ -e "$conf" ] || continue
        ln -sfn "$conf" "$out/$(basename "$conf")"
      done
    done
    ${lib.optionalString (
      cfg.rules != [ ]
    ) "ln -s ${systemdTranslate.toTmpfilesConfFile "ekaos" cfg.rules} $out/00-ekaos.conf"}
  '';
in

{
  options.tmpfiles = {
    rules = mkOption {
      type = types.listOf (types.submodule tmpfilesOpts.ruleOptions);
      default = [ ];
      example = literalExpression ''
        [
          { type = "directory"; path = "/var/lib/myapp"; mode = "0750"; user = "myapp"; group = "myapp"; }
          { type = "file"; path = "/var/lib/myapp/config"; mode = "0644"; content = "key=value"; }
          { type = "symlink"; path = "/run/mylink"; target = "/actual/path"; replace = true; }
          { type = "copy"; path = "/var/lib/myapp/templates"; source = "''${pkgs.myapp}/share/templates"; }
        ]
      '';
      description = ''
        Cross-platform declarative file/directory state rules.
        Translated to tmpfiles.d(5) on systemd and to shell commands on
        runit/launchd/BSD (and during activation on every platform).
      '';
    };

    packages = mkOption {
      type = types.listOf types.package;
      default = [ ];
      example = literalExpression "[ pkgs.colord ]";
      description = ''
        Packages whose `lib/tmpfiles.d/*.conf` snippets are installed into
        /etc/tmpfiles.d. These are in systemd's format and only take effect
        with the systemd service manager.
      '';
    };

    directory = mkOption {
      type = types.package;
      internal = true;
      readOnly = true;
      default = tmpfilesDir;
      description = "The merged tmpfiles.d directory linked to /etc/tmpfiles.d.";
    };
  };

  config = mkMerge [
    (mkIf onSystemd {
      environment.etc."tmpfiles.d".source = tmpfilesDir;
    })

    # For all platforms: run shell-based tmpfiles during activation.
    # On systemd, systemd-tmpfiles applies the same rules natively; the shell
    # pass makes them hold during activation, before systemd starts.
    (mkIf (cfg.rules != [ ]) {
      system.activationScripts.tmpfiles = stringAfter [
        "etc"
        "users"
      ] (shellTranslate.toShellCommands cfg.rules);
    })
  ];
}
