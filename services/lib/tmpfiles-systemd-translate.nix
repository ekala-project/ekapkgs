# Translate structured tmpfiles rules to systemd tmpfiles.d(5) format
{ lib, pkgs }:

let
  inherit (lib) concatMapStrings;

  # Fields are whitespace separated and C-unescaped; "%" introduces a
  # specifier. Rules are literal, so escape all of that.
  escapeField =
    s: lib.replaceStrings [ "%" ] [ "%%" ] (lib.strings.escapeC [ "\t" "\n" "\r" " " "\\" ] s);

  orDash = v: if v == null then "-" else v;

  # Convert a structured rule to a tmpfiles.d line
  ruleToTmpfilesLine =
    rule:
    let
      plus = lib.optionalString rule.replace "+";
      typeChar =
        {
          directory = "d";
          file = "f${plus}";
          write = "w";
          symlink = "L${plus}";
          copy = "C${plus}";
          remove = if rule.recursive then "R" else "r";
          permissions = "z";
          recursive-permissions = "Z";
          exclude = "x";
        }
        .${rule.type};
      argument =
        if rule.type == "symlink" then
          rule.target
        else if rule.type == "copy" then
          rule.source
        else if rule.type == "file" || rule.type == "write" then
          rule.content
        else
          null;
    in
    lib.concatStringsSep " " [
      typeChar
      (escapeField rule.path)
      (orDash rule.mode)
      (orDash rule.user)
      (orDash rule.group)
      (orDash rule.age)
      (if argument == null then "-" else escapeField argument)
    ]
    + "\n";

  toTmpfilesConf = concatMapStrings ruleToTmpfilesLine;
in
{
  inherit toTmpfilesConf;

  # Generate tmpfiles.d config as a derivation
  toTmpfilesConfFile = name: rules: pkgs.writeText "${name}-tmpfiles.conf" (toTmpfilesConf rules);
}
