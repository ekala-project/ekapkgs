# Helpers shared by the monitoring modules (not a module itself)
{ lib, pkgs }:

rec {
  # pkgs.formats.yaml needs remarshal, which ekapkgs does not package, so
  # configs are written as JSON: every JSON document is valid YAML, and
  # Prometheus, Alertmanager and Grafana all read YAML 1.2. Writing the file
  # with writeText also keeps it free of build-time tools.
  yaml = {
    type = (pkgs.formats.json { }).type;
    generate = name: value: pkgs.writeText name (builtins.toJSON (filterValid value));
  };

  # Drop nulls (unset typed options) and module-system internals, so
  # submodule-typed values and NixOS-style configs render cleanly.
  filterValid =
    x:
    if lib.isDerivation x then
      x
    else if lib.isAttrs x then
      lib.mapAttrs (_: filterValid) (lib.filterAttrs (n: v: n != "_module" && v != null) x)
    else if lib.isList x then
      map filterValid x
    else
      x;

  # Render a systemd boolean; the unit renderer would turn false into "".
  yesNo = b: if b then "yes" else "no";
}
