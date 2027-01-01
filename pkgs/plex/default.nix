# The Plex package that we run: a wrapper script around the "raw" package.
#
# Unlike nixpkgs, this does not use a buildFHSEnv: the Plex binaries are
# self-contained (they ship their own musl loader and libraries and use a
# RUNPATH of $ORIGIN/lib), so they run unmodified from the store. The only
# FHS-specific trick nixpkgs needs is handled here by seeding writable copies
# of the base database into the data directory before Plex starts.
{
  lib,
  stdenvNoCC,
  writeScript,
  bash,
  coreutils,
  findutils,
  plexRaw,

  # Old argument for overriding the Plex data directory; not used for this
  # version of Plex, but still around for backwards-compatibility.
  dataDir ? "/var/lib/plex",
}:

let
  # This script is run when we start our Plex binary
  runScript = writeScript "plex-run-script" ''
    #!${bash}/bin/bash

    set -eu

    PATH=${
      lib.makeBinPath [
        coreutils
        findutils
      ]
    }''${PATH:+:$PATH}

    # The root path to our Plex installation
    root=${plexRaw}/lib/plexmediaserver

    # Path to where we're storing our Plex data files. We default to storing
    # them in the user's home directory under the XDG-compatible location, but
    # allow overriding with an environment variable so the location can be
    # configured in our EkaOS module.
    if [[ -z "''${PLEX_DATADIR:-}" ]]; then
      PLEX_DATADIR="''${PLEX_MEDIA_SERVER_APPLICATION_SUPPORT_DIR:-$HOME/.local/share/plex}"
    fi
    if [[ ! -d "$PLEX_DATADIR" ]]; then
      echo "Creating Plex data directory: $PLEX_DATADIR"
      mkdir -p "$PLEX_DATADIR"
    fi

    # On first start Plex copies its base database from the (read-only) store
    # into the data directory, preserving the read-only mode, and then fails
    # with "attempt to write a readonly database". Seed writable copies first.
    dbDir="$PLEX_DATADIR/Plex Media Server/Plug-in Support/Databases"
    for db in com.plexapp.plugins.library.db com.plexapp.plugins.library.blobs.db; do
      if [[ ! -e "$dbDir/$db" ]]; then
        echo "Copying base database file to: $dbDir/$db"
        mkdir -p "$dbDir"
        cat "${plexRaw.basedb}" > "$dbDir/$db"
      fi
    done

    # If we have a plugin list, we create plugins in the data directory as
    # expected. This is a colon-separated list of paths.
    if [[ -n "''${PLEX_PLUGINS:-}" ]]; then
      echo "Preparing plugin directory"

      pluginDir="$PLEX_DATADIR/Plex Media Server/Plug-ins"
      test -d "$pluginDir" || mkdir -p "$pluginDir"

      # First, remove all of the symlinks in the plugins directory.
      while IFS= read -r -d $'\0' f; do
        echo "Removing plugin symlink: $f"
        rm "$f"
      done < <(find "$pluginDir" -type l -print0)

      echo "Symlinking plugins"
      IFS=':' read -ra pluginsArray <<< "$PLEX_PLUGINS"
      for path in "''${pluginsArray[@]}"; do
        dest="$pluginDir/$(basename "$path")"

        if [[ ! -d "$path" ]]; then
          echo "Error symlinking plugin from $path: no such directory"
        elif [[ -d "$dest" || -L "$dest" ]]; then
          echo "Error symlinking plugin from $path to $dest: file or directory already exists"
        else
          echo "Symlinking plugin at: $path"
          ln -s "$path" "$dest"
        fi
      done
    fi

    if [[ -n "''${PLEX_SCANNERS:-}" ]]; then
      for scannerType in Common Movies Music Series; do
        echo "Preparing $scannerType scanners directory"

        scannerDir="$PLEX_DATADIR/Plex Media Server/Scanners/$scannerType"
        test -d "$scannerDir" || mkdir -p "$scannerDir"

        # First, remove all of the symlinks in the scanners directory.
        echo "Removing old symlinks"
        while IFS= read -r -d $'\0' f; do
          echo "Removing scanner symlink: $f"
          rm "$f"
        done < <(find "$scannerDir" -type l -print0)

        echo "Symlinking scanners"
        IFS=':' read -ra scannersArray <<< "$PLEX_SCANNERS"
        for path in "''${scannersArray[@]}"; do
          # The provided source should contain a 'Scanners' directory; symlink
          # from inside that.
          subpath="$path/Scanners/$scannerType"
          while IFS= read -r -d $'\0' file; do
            dest="$scannerDir/$(basename "$file")"

            if [[ -f "$dest" || -L "$dest" ]]; then
              echo "Error symlinking scanner from $file to $dest: file or directory already exists"
            else
              echo "Symlinking scanner at: $file"
              ln -s "$file" "$dest"
            fi
          done < <(find "$subpath" -type f -print0)
        done
      done
    fi

    # Tell Plex to use the data directory as the "Application Support"
    # directory, otherwise it tries to write things into the user's home
    # directory.
    export PLEX_MEDIA_SERVER_APPLICATION_SUPPORT_DIR="$PLEX_DATADIR"

    # Tell Plex where the 'home' directory for itself is.
    export PLEX_MEDIA_SERVER_HOME="$root"

    # Actually run Plex, appending the libraries from the Plex package to
    # LD_LIBRARY_PATH (so e.g. GPU drivers from the system take precedence).
    LD_LIBRARY_PATH=''${LD_LIBRARY_PATH:-}''${LD_LIBRARY_PATH:+:}$root/lib exec "$root/Plex Media Server" "$@"
  '';
in

stdenvNoCC.mkDerivation {
  pname = "plexmediaserver";
  inherit (plexRaw) version;

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/bin
    ln -s ${runScript} $out/bin/plexmediaserver
    runHook postInstall
  '';

  passthru = {
    inherit plexRaw;
  };

  meta = plexRaw.meta // {
    mainProgram = "plexmediaserver";
  };
}
