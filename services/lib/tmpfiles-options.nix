# Cross-platform tmpfiles options
# Structured rules for declarative file/directory state management.
#
# Rules are service-manager agnostic: they are rendered to tmpfiles.d(5) for
# systemd and to plain shell for runit/launchd/rc.d (see
# tmpfiles-systemd-translate.nix and tmpfiles-shell-translate.nix).
{ lib }:

let
  inherit (lib) types mkOption;
in
{
  # A single tmpfile rule
  ruleOptions = {
    options = {
      type = mkOption {
        type = types.enum [
          "directory"
          "file"
          "write"
          "symlink"
          "copy"
          "remove"
          "permissions"
          "recursive-permissions"
          "exclude"
        ];
        description = ''
          Rule type (tmpfiles.d equivalent in brackets):
            directory — create a directory if missing (d)
            file — create a file if missing, optionally with `content`;
              with `replace`, truncate and rewrite it on every run (f, f+)
            write — write `content` to a file only if it already exists (w)
            symlink — create a symbolic link to `target`; with `replace`,
              replace whatever is at `path` (L, L+)
            copy — recursively copy `source` to `path` if missing; with
              `replace`, remove what is at `path` first (C, C+)
            remove — remove `path`; with `recursive`, including its
              contents (r, R)
            permissions — set ownership/mode of `path` if it exists (z)
            recursive-permissions — the same, recursively (Z)
            exclude — never clean up `path` during age-based cleanup (x)
        '';
      };

      path = mkOption {
        type = types.str;
        example = "/var/lib/myapp";
        description = "Target path for the rule. Taken literally (no specifier expansion).";
      };

      mode = mkOption {
        type = types.nullOr types.str;
        default = null;
        example = "0644";
        description = ''
          Permissions (octal string). `null` keeps the default: 0755 for
          new directories, 0644 for new files, unchanged for
          (recursive-)permissions.
        '';
      };

      user = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = ''
          Owner user. `null` means root for created paths and unchanged for
          (recursive-)permissions.
        '';
      };

      group = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = ''
          Owner group. `null` means root for created paths and unchanged for
          (recursive-)permissions.
        '';
      };

      age = mkOption {
        type = types.nullOr types.str;
        default = null;
        example = "10d";
        description = ''
          Cleanup age for directories: entries older than this are removed
          periodically. Format: number + suffix (s, m, h, d, w).
          Only honoured where the service manager supports cleanup
          (systemd-tmpfiles-clean); ignored by the shell fallback.
        '';
      };

      replace = mkOption {
        type = types.bool;
        default = false;
        description = ''
          For file, symlink and copy rules: replace an existing path instead
          of leaving it alone.
        '';
      };

      recursive = mkOption {
        type = types.bool;
        default = false;
        description = "For remove rules: also remove directory contents.";
      };

      content = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "File content (for file and write rules). Taken literally.";
      };

      target = mkOption {
        type = types.nullOr types.str;
        default = null;
        example = "/actual/path";
        description = "Symlink target (for symlink rules).";
      };

      source = mkOption {
        type = types.nullOr types.str;
        default = null;
        example = lib.literalExpression ''"''${pkgs.foo}/share/foo/defaults"'';
        description = "Copy source (for copy rules).";
      };
    };
  };
}
