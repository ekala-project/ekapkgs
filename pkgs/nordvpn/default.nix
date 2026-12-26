{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  iproute2,
  iptables,
  libcap_ng,
  libnl,
  libxml2,
  procps,
  sqlite,
  wireguard-tools,
}:

let
  platformMap = {
    x86_64-linux = "amd64";
    aarch64-linux = "arm64";
  };

  system = stdenv.hostPlatform.system;
  debArch = platformMap.${system} or (throw "nordvpn: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-nZBo88g9g5WXtyS2uTNZ8K4G5132APHNYBwv4CjLFz4=";
    aarch64-linux = "sha256-kBrjSMxCYHAYONRF+HJkfvpiiaZSFgXpB1oPePjh9aQ=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "nordvpn";
  version = "6.2.1";

  src = fetchurl {
    url = "https://repo.nordvpn.com/deb/nordvpn/debian/pool/main/n/nordvpn/nordvpn_${finalAttrs.version}_${debArch}.deb";
    hash = hashes.${system};
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    libcap_ng
    libnl
    libxml2
    sqlite
    stdenv.cc.cc.lib
  ];

  dontConfigure = true;

  dontBuild = true;

  dontStrip = true;

  unpackPhase = ''
    runHook preUnpack
    dpkg --fsys-tarfile "$src" | tar --extract
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/lib $out/share/nordvpn $out/lib/systemd
    if [ -d usr/bin ]; then
      cp -a usr/bin/. $out/bin/
    fi
    if [ -d usr/sbin ]; then
      cp -a usr/sbin/. $out/bin/
    fi
    if [ -d usr/lib/nordvpn ]; then
      cp -a usr/lib/nordvpn $out/lib/nordvpn
    fi
    if [ -d usr/share ]; then
      cp -a usr/share/. $out/share/
    fi
    if [ -d var/lib/nordvpn/data ]; then
      cp -a var/lib/nordvpn/data $out/share/nordvpn/data
    fi
    if [ -d usr/lib/systemd ]; then
      cp -a usr/lib/systemd/. $out/lib/systemd/
      rm -f $out/lib/systemd/system/nordvpn.service
    fi

    if [ -x $out/bin/nordvpnd ]; then
      wrapProgram $out/bin/nordvpnd \
        --prefix PATH : ${
          lib.makeBinPath [
            iproute2
            iptables
            procps
            wireguard-tools
          ]
        }
    fi

    for unit in $(find $out/lib/systemd -type f 2>/dev/null); do
      sed -i -E \
        -e "s|/usr/sbin/|$out/bin/|g" \
        -e "s|/usr/bin/|$out/bin/|g" \
        "$unit"
    done

    runHook postInstall
  '';

  preFixup = ''
    addAutoPatchelfSearchPath $out/lib/nordvpn
  '';

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "CLI client and daemon for NordVPN";
    homepage = "https://nordvpn.com/download/linux/";
    license = lib.licenses.gpl3Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "nordvpn";
  };
})
