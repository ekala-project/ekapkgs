# keyd — key remapping daemon
{
  config,
  lib,
  pkgs,
  ...
}:

with lib;

let
  cfg = config.services.keyd;

  iniFormat = pkgs.formats.ini { };

  keyboardOptions = {
    options = {
      ids = mkOption {
        type = types.listOf types.str;
        default = [ "*" ];
        example = [
          "*"
          "-0123:0456"
        ];
        description = "Device identifiers, as shown by {manpage}`keyd(1)`.";
      };

      settings = mkOption {
        inherit (iniFormat) type;
        default = { };
        example = {
          main = {
            capslock = "overload(control, esc)";
            rightalt = "layer(rightalt)";
          };
          rightalt = {
            j = "down";
            k = "up";
            h = "left";
            l = "right";
          };
        };
        description = ''
          Configuration, except the `ids` section, written to
          {file}`/etc/keyd/<keyboard>.conf`. Use key names for non-alphanumeric
          keys, e.g. `equal` instead of `=`. See <https://github.com/rvaiya/keyd>.
        '';
      };

      extraConfig = mkOption {
        type = types.lines;
        default = "";
        example = ''
          [control+shift]
          h = left
        '';
        description = ''
          Extra configuration appended to the file, e.g. compound layers that
          must come after the layers they are made of. Do not write the `ids`
          section here; use `ids`.
        '';
      };
    };
  };

  keyboardFile = name: kb: ''
    [ids]
    ${concatStringsSep "\n" kb.ids}

    ${generators.toINI { } kb.settings}
    ${kb.extraConfig}
  '';
in

{
  options.services.keyd = {
    enable = mkEnableOption "keyd, a key remapping daemon";

    package = mkOption {
      type = types.package;
      default = pkgs.keyd;
      description = "keyd package to use.";
    };

    keyboards = mkOption {
      type = types.attrsOf (types.submodule keyboardOptions);
      default = { };
      example = literalExpression ''
        {
          default = {
            ids = [ "*" ];
            settings.main.capslock = "overload(control, esc)";
          };
          externalKeyboard = {
            ids = [ "1ea7:0907" ];
            settings.main.esc = "capslock";
          };
        }
      '';
      description = ''
        Configuration for one or more sets of devices. Each attribute becomes
        {file}`/etc/keyd/<name>.conf`.
      '';
    };
  };

  config = mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];

    environment.etc = mapAttrs' (
      name: kb: nameValuePair "keyd/${name}.conf" { text = keyboardFile name kb; }
    ) cfg.keyboards;

    # keyd creates its virtual keyboard through /dev/uinput.
    hardware.uinput.enable = mkDefault true;

    systemd.packages = [ cfg.package ];

    systemd.services.keyd = {
      wantedBy = [ "multi-user.target" ];
      # keyd only reads its configuration at startup.
      restartTriggers = mapAttrsToList keyboardFile cfg.keyboards;
    };
  };
}
