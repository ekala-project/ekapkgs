# Static user and group ids for accounts created by ekapkgs' ekaos modules
#
# Extends corepkgs' ids.uids/ids.gids (ekaos/modules/misc/ids.nix there),
# which every system user needs. As in corepkgs, an account NixOS has an
# id for keeps it, so state moved from NixOS keeps its ownership. Ids
# NixOS never assigned come from 950 upward, clear of corepkgs' 900+ range.
# users-groups.nix asserts that no two accounts share an id.
{
  config.ids = {
    uids = {
      caddy = 239; # NixOS's
      ekapkgs = 950;
    };

    gids = {
      caddy = 239; # NixOS's
      ekapkgs = 950;
    };
  };
}
