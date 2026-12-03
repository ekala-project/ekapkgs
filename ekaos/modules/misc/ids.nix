# Static user and group ids for the accounts ekapkgs' EkaOS modules create
#
# Extends corepkgs' ekaos/modules/misc/ids.nix, which explains why system
# accounts need fixed ids. Numbers are NixOS's where it has one; check
# corepkgs' list before adding one here so the two never collide.
{
  config.ids = {
    uids = {
      grafana = 196; # NixOS's
      prometheus = 255; # NixOS's
      node-exporter = 9100; # what corepkgs' prometheus-node-exporter uses
    };

    gids = {
      grafana = 196; # NixOS leaves the group dynamic; reuse the uid
      prometheus = 255; # NixOS's
      node-exporter = 9100;
    };
  };
}
