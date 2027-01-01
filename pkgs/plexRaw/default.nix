{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  writeScript,
  curl,
  jq,
  common-updater-scripts,
}:

# The raw package that fetches and extracts the Plex .deb. Override the source
# and version of this derivation if you want to use a Plex Pass version of the
# server, and the "plex" wrapper and corresponding EkaOS module should
# automatically pick up the changes.
stdenv.mkDerivation rec {
  version = "1.43.5.11079-b3b13e506";
  pname = "plexmediaserver";

  # Fetch the source
  src =
    if stdenv.hostPlatform.system == "aarch64-linux" then
      fetchurl {
        url = "https://downloads.plex.tv/plex-media-server-new/${version}/debian/plexmediaserver_${version}_arm64.deb";
        sha256 = "05q7403bdxa2fhwagsnjhv3k2gv5xzif8iwb18a49qw6z0bnpwwa";
      }
    else
      fetchurl {
        url = "https://downloads.plex.tv/plex-media-server-new/${version}/debian/plexmediaserver_${version}_amd64.deb";
        sha256 = "01m2hwngl54nfq7gjiplkpp3in0z2iwq4ff4bj96wvg0jwfagsbl";
      };
  outputs = [
    "out"
    "basedb"
  ];

  nativeBuildInputs = [ dpkg ];

  # ekapkgs' dpkg has no setup hook for unpacking .deb sources
  unpackCmd = "dpkg-deb -x $curSrc .";
  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/lib"
    cp -dr --no-preserve='ownership' usr/lib/plexmediaserver $out/lib/

    # Location of the initial Plex plugins database. Plex copies it into the
    # data directory preserving its (read-only, in the store) mode, so the
    # "plex" wrapper seeds writable copies first; keep it available in the
    # 'basedb' output for that.
    cat $out/lib/plexmediaserver/Resources/com.plexapp.plugins.library.db > $basedb
    runHook postInstall
  '';

  # The Plex binaries are self-contained (bundled musl loader, RUNPATH
  # $ORIGIN/lib) and run unmodified; don't patch anything.
  dontPatchShebangs = true;
  dontStrip = true;
  dontPatchELF = true;
  dontAutoPatchelf = true;

  passthru.updateScript = writeScript "${pname}-updater" ''
    #!${stdenv.shell}
    set -eu -o pipefail
    PATH=${
      lib.makeBinPath [
        curl
        jq
        common-updater-scripts
      ]
    }:$PATH

    plexApiJson=$(curl -sS https://plex.tv/api/downloads/5.json)
    latestVersion="$(echo $plexApiJson | jq .computer.Linux.version | tr -d '"\n')"

    for platform in ${lib.concatStringsSep " " meta.platforms}; do
      arch=$(echo $platform | cut -d '-' -f1)
      dlUrl="$(echo $plexApiJson | jq --arg arch "$arch" -c '.computer.Linux.releases[] | select(.distro == "debian") | select(.build | contains($arch)) .url' | tr -d '"\n')"

      latestSha="$(nix-prefetch-url $dlUrl)"

      update-source-version plexRaw "$latestVersion" "$latestSha" --system=$platform --ignore-same-version
    done
  '';

  meta = {
    homepage = "https://plex.tv/";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.unfree;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    description = "Media library streaming server";
    longDescription = ''
      Plex is a media server which allows you to store your media and play it
      back across many different devices.
    '';
  };
}
