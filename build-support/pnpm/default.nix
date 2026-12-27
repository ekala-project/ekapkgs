# Private to apps using pnpm's SQL-based store. Corepkgs currently provides
# fetcher versions 1-3. Do not change the hash format of existing consumers.
{
  lib,
  stdenvNoCC,
  callPackage,
  fetchurl,
  jq,
  moreutils,
  cacert,
  makeSetupHook,
  nodejs,
  pnpm,
  pnpmFixupStateDb,
  sqlite,
  writableTmpDirAsHomeHook,
  zstd,
}:
let
  # Pin the pnpm implementation along with each fixed-output store.
  jsPnpm =
    base: version: hash:
    base.overrideAttrs {
      inherit version;
      src = fetchurl {
        url = "https://registry.npmjs.org/pnpm/-/pnpm-${version}.tgz";
        inherit hash;
      };
    };
in
{
  pnpm_10 = jsPnpm pnpm.v10 "10.34.7" "sha256-xyn2U44AXSNIiZEEZv0cTESv+wso6obZP8+IqhrvppQ=";
  pnpm_11 = jsPnpm pnpm.v11 "11.27.0" "sha256-QKMlFaJVB/jyJt+74lOA4vBTlEwuzGTAwcuYtBy7ke8=";
  pnpm_12 = callPackage ./pnpm-12.nix { };

  fetchPnpmDeps =
    {
      hash,
      pname,
      pnpm,
      pnpmWorkspaces ? [ ],
      prePnpmInstall ? "",
      fetcherVersion,
      ...
    }@args:
    assert builtins.elem fetcherVersion [
      4
      5
    ];
    stdenvNoCC.mkDerivation (
      (removeAttrs args [
        "hash"
        "pname"
      ])
      // {
        name = "${pname}-pnpm-deps";

        nativeBuildInputs = [
          cacert
          jq
          moreutils
          pnpm
          nodejs
          pnpmFixupStateDb
          sqlite
          writableTmpDirAsHomeHook
          zstd
        ];

        impureEnvVars = lib.fetchers.proxyImpureEnvVars ++ [ "NIX_NPM_REGISTRY" ];

        dontConfigure = true;
        dontBuild = true;

        installPhase = ''
          runHook preInstall
          mkdir "$out"
          storePath=$(mktemp -d)
          pushd "$HOME"
          ${
            if lib.versionAtLeast pnpm.version "11" then
              ''
                export pnpm_config_pm_on_fail=ignore
                export pnpm_config_side_effects_cache=false
                export pnpm_config_update_notifier=false
                export pnpm_config_force_ignores_platform=true
              ''
            else
              ''
                pnpm config set manage-package-manager-versions false
                pnpm config set side-effects-cache false
                pnpm config set update-notifier false
              ''
          }
          popd

          pnpm config set reporter append-only
          pnpm config set store-dir "$storePath"
          ${prePnpmInstall}

          ${lib.optionalString (fetcherVersion == 5) ''
            # The virtual store contains materialized packages. Keep that
            # installation-specific data outside the archived store.
            virtualStorePath=$(mktemp -d)
            ${
              let
                prefix = if lib.versionAtLeast pnpm.version "11" then "pnpm" else "npm";
              in
              ''
                export ${prefix}_config_virtual_store_dir="$virtualStorePath"
                export ${prefix}_config_global_virtual_store_dir="$virtualStorePath"
              ''
            }
          ''}

          pnpm install --force --ignore-scripts --frozen-lockfile \
            ${lib.escapeShellArgs (map (ws: "--filter=${ws}") pnpmWorkspaces)} \
            ''${NIX_NPM_REGISTRY:+--registry="$NIX_NPM_REGISTRY"}

          echo ${toString fetcherVersion} > "$out/.fetcher-version"
          runHook postInstall
        '';

        fixupPhase = ''
          runHook preFixup
          rm -rf "$storePath"/{v3,v10,v11}/tmp
          while IFS= read -r -d "" file; do
            jq --sort-keys "del(.. | .checkedAt?)" "$file" | sponge "$file"
          done < <(find "$storePath" -name "*.json" -print0)

          # A logical SQL dump avoids nondeterministic SQLite file metadata.
          if [ -f "$storePath/v11/index.db" ]; then
            pnpm-fixup-state-db "$storePath/v11"
            sqlite3 "$storePath/v11/index.db" .dump > "$storePath/v11/index.db.sql"
            rm "$storePath/v11/index.db"
            ${lib.optionalString (lib.versionAtLeast sqlite.version "3.53.0") ''
              # Normalize SQLite's new lowercase BLOB prefix to the old format.
              sed -i "s/,x'/,X'/g" "$storePath/v11/index.db.sql"
            ''}
          fi

          rm -rf "$storePath"/{v3,v10,v11}/projects
          find "$storePath" -type f -name "*-exec" -exec chmod 555 {} +
          find "$storePath" -type f -not -name "*-exec" -exec chmod 444 {} +
          find "$storePath" -type d -exec chmod 555 {} +
          tar --sort=name --mtime="@$SOURCE_DATE_EPOCH" \
            --owner=0 --group=0 --numeric-owner \
            --pax-option=exthdr.name=%d/PaxHeaders/%f,delete=atime,delete=ctime \
            -C "$storePath" --zstd -cf "$out/pnpm-store.tar.zst" .
          runHook postFixup
        '';

        outputHash = hash;
        outputHashMode = "recursive";
      }
    );

  pnpmConfigHook = makeSetupHook {
    name = "pnpm-config-hook";
    propagatedBuildInputs = [
      sqlite
      writableTmpDirAsHomeHook
      zstd
    ];
    substitutions = {
      npmArch = stdenvNoCC.targetPlatform.node.arch;
      npmPlatform = stdenvNoCC.targetPlatform.node.platform;
    };
    meta.license = lib.licenses.mit;
  } ./pnpm-config-hook.sh;
}
