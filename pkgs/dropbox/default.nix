{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  dbus,
  fontconfig,
  glib,
  libglvnd,
  libice,
  libsm,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxmu,
  libxrender,
  libxslt,
  libxxf86vm,
  xdg-utils,
  zlib,
}:

let
  platformMap = {
    x86_64-linux = "x86_64";
    aarch64-linux = "aarch64";
  };

  system = stdenv.hostPlatform.system;
  arch = platformMap.${system} or (throw "dropbox: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-qlMi2mGytdaTQYffWpbaU2uCKAb3uM+WWFSWKINCAtc=";
    aarch64-linux = "sha256-PLEplrmJrRJ+bgLidqSoXBReZs4OsXeLCgL4s0qGcCk=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "dropbox";
  version = "283.4.6250";

  src = fetchurl {
    url = "https://edge.dropboxstatic.com/dbx-releng/client/dropbox-lnx.${arch}-${finalAttrs.version}.tar.gz";
    hash = hashes.${system};
  };

  sourceRoot = ".";

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
    copyDesktopItems
  ];

  buildInputs = [
    dbus
    fontconfig
    glib
    libglvnd
    libice
    libsm
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxmu
    libxrender
    libxslt
    libxxf86vm
    stdenv.cc.cc.lib
    zlib
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "dropbox";
      desktopName = "Dropbox";
      genericName = "File Synchronizer";
      comment = "Sync your files across computers and to the web";
      exec = "dropbox";
      icon = "dropbox";
      categories = [
        "Network"
        "FileTransfer"
      ];
      startupNotify = false;
    })
  ];

  dontConfigure = true;

  dontBuild = true;

  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/dropbox $out/bin $out/lib/systemd/user
    cp -a .dropbox-dist/dropbox-lnx.${arch}-${finalAttrs.version}/. $out/lib/dropbox/
    chmod 0755 $out/lib/dropbox/*.so* 2>/dev/null || true

    makeWrapper $out/lib/dropbox/dropbox $out/bin/dropbox \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]}

    cat > $out/lib/systemd/user/dropbox.service <<EOF
    [Unit]
    Description=Dropbox

    [Service]
    Type=simple
    ExecStart=$out/bin/dropbox
    ExecReload=/bin/kill -HUP \$MAINPID
    KillMode=process
    Restart=on-failure

    [Install]
    WantedBy=default.target
    EOF

    runHook postInstall
  '';

  preFixup = ''
    addAutoPatchelfSearchPath $out/lib/dropbox
  '';

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "Online stored folders (daemon version)";
    homepage = "https://www.dropbox.com/";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "dropbox";
  };
})
