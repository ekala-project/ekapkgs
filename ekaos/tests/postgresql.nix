# PostgreSQL test
#
# Extensions from `extensions` are loadable, `initdbArgs` reach initdb, and
# `authentication`/`identMap` rules take precedence over the default
# pg_hba.conf rules.

{ pkgs, ... }:

let
  ekapkgsModules = import ../modules/module-list.nix;
in

{
  name = "postgresql";

  meta = {
    description = "Test the PostgreSQL module (extensions, initdb args, pg_hba/pg_ident)";
    timeout = 600;
  };

  nodes = {
    machine =
      { pkgs, ... }:
      {
        imports = ekapkgsModules;

        boot.kernelPackages = pkgs.linux.pkgs;
        boot.loader.systemd-boot.enable = true;
        virtualisation.enable = true;

        services.postgresql = {
          enable = true;
          extensions = ps: [ ps.pgvector ];
          initdbArgs = [ "--data-checksums" ];
          # root may connect as the postgres role over the socket; without
          # precedence over the default `local all all peer` rule this would
          # be rejected (peer auth for root has no matching role).
          authentication = ''
            local all postgres peer map=superuser
          '';
          identMap = ''
            superuser root     postgres
            superuser postgres postgres
          '';
        };
      };
  };

  testScript = ''
    machine.start()
    machine.wait_for_unit("postgresql.service")
    machine.wait_until_succeeds("psql -U postgres -c 'SELECT 1'")

    # identMap + authentication: root connects as postgres
    machine.succeed("psql -U postgres -tAc 'SELECT current_user' | grep -qx postgres")

    # initdbArgs
    machine.succeed("psql -U postgres -tAc 'SHOW data_checksums' | grep -qx on")

    # extensions
    machine.succeed("psql -U postgres -c 'CREATE EXTENSION vector'")
    machine.succeed("psql -U postgres -tAc \"SELECT '[1,2,3]'::vector\" | grep -qF '[1,2,3]'")

    machine.shutdown()
  '';
}
