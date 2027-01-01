# Per-user VSCode configuration
#
# Extends home.users.<name> with VSCode options.
# Optionally wraps VSCode in an FHS environment with extra packages,
# and manages the user settings.json, keybindings.json and tasks.json.
#
# Usage:
#   home.users.alice.programs.vscode = {
#     enable = true;
#     # package = pkgs.vscodium;
#     # With FHS wrapping:
#     fhs.enable = true;
#     fhs.packages = ps: with ps; [ zlib rustup ];
#     userSettings = {
#       "editor.fontSize" = 14;
#       "files.trimTrailingWhitespace" = true;
#     };
#     keybindings = [
#       { key = "ctrl+shift+t"; command = "workbench.action.terminal.new"; }
#     ];
#   };
{ lib, pkgs, ... }:

let
  inherit (lib)
    mkOption
    mkEnableOption
    mkIf
    mkMerge
    types
    literalExpression
    ;

  jsonFormat = pkgs.formats.json { };

  # Name of the per-user configuration directory, by package pname
  # (same mapping as home-manager's programs.vscode).
  configDirNames = {
    vscode = "Code";
    vscode-insiders = "Code - Insiders";
    vscodium = "VSCodium";
    openvscode-server = "OpenVSCode Server";
  };

  vscodeOpts =
    { config, ... }:
    let
      cfg = config.programs.vscode;

      effectivePackage =
        if cfg.fhs.enable then cfg.package.fhsWithPackages cfg.fhs.packages else cfg.package;

      configDirName = configDirNames.${cfg.package.pname} or "Code";

      userDir =
        if pkgs.stdenv.hostPlatform.isDarwin then
          "Library/Application Support/${configDirName}/User"
        else
          ".config/${configDirName}/User";
    in
    {
      options.programs.vscode = {
        enable = mkEnableOption "per-user VSCode";

        package = mkOption {
          type = types.package;
          default = pkgs.vscode;
          defaultText = literalExpression "pkgs.vscode";
          example = literalExpression "pkgs.vscodium";
          description = ''
            VSCode package to install. With fhs.enable, its
            fhsWithPackages is used instead. The pname also selects the
            configuration directory (Code, VSCodium, ...).
          '';
        };

        fhs = {
          enable = mkEnableOption "FHS-compatible VSCode wrapper";

          packages = mkOption {
            type = types.functionTo (types.listOf types.package);
            default = _: [ ];
            example = literalExpression "ps: with ps; [ zlib rustup ]";
            description = ''
              Function from the package set to a list of packages
              available inside the FHS environment.
            '';
          };
        };

        userSettings = mkOption {
          type = jsonFormat.type;
          default = { };
          example = literalExpression ''
            {
              "editor.fontSize" = 14;
              "files.autoSave" = "off";
            }
          '';
          description = ''
            Written to the user settings.json. When non-empty the file is
            managed (read-only), so changes made from the settings UI do
            not persist.
          '';
        };

        keybindings = mkOption {
          type = types.listOf jsonFormat.type;
          default = [ ];
          example = literalExpression ''
            [
              {
                key = "ctrl+c";
                command = "editor.action.clipboardCopyAction";
                when = "textInputFocus";
              }
            ]
          '';
          description = "Written to the user keybindings.json when non-empty.";
        };

        userTasks = mkOption {
          type = jsonFormat.type;
          default = { };
          example = literalExpression ''
            {
              version = "2.0.0";
              tasks = [ { type = "shell"; label = "Hello"; command = "echo hello"; } ];
            }
          '';
          description = "Written to the user tasks.json when non-empty.";
        };
      };

      config = mkIf cfg.enable (mkMerge [
        { packages = [ effectivePackage ]; }

        (mkIf (cfg.userSettings != { }) {
          file."${userDir}/settings.json".text = builtins.toJSON cfg.userSettings;
        })

        (mkIf (cfg.keybindings != [ ]) {
          file."${userDir}/keybindings.json".text = builtins.toJSON cfg.keybindings;
        })

        (mkIf (cfg.userTasks != { }) {
          file."${userDir}/tasks.json".text = builtins.toJSON cfg.userTasks;
        })
      ]);
    };
in

{
  options.home.users = mkOption {
    type = types.attrsOf (types.submodule vscodeOpts);
  };
}
