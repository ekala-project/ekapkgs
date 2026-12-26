{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  adwaita-icon-theme,
  alsa-lib,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  glib,
  gsettings-desktop-schemas,
  gtk3,
  libdrm,
  libgbm,
  libglvnd,
  libnotify,
  libpulseaudio,
  libsecret,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxrandr,
  nspr,
  nss,
  pango,
  pipewire,
  systemdLibs,
  vulkan-loader,
  wayland,
  xdg-utils,
}:

let
  platformMap = {
    x86_64-linux = "linux-x64";
    aarch64-linux = "linux-arm";
  };

  system = stdenv.hostPlatform.system;
  archDir = platformMap.${system} or (throw "antigravity: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-BOq3wSk5VWv8HetnDe/xYJ7Cpxud8hwCwpKqSkeUlcc=";
    aarch64-linux = "sha256-kXPHtYQvzN3D+1nmqEja4mPOHmmNBn0xr11hOsE3B68=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "antigravity";
  version = "2.43.1-4643048328658944";

  src = fetchurl {
    url = "https://storage.googleapis.com/antigravity-public/antigravity-hub/${finalAttrs.version}/${archDir}/Antigravity.deb";
    hash = hashes.${system};
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    adwaita-icon-theme
    alsa-lib
    at-spi2-core
    cairo
    cups
    dbus
    expat
    glib
    gsettings-desktop-schemas
    gtk3
    libdrm
    libgbm
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    nspr
    nss
    pango
    stdenv.cc.cc.lib
    systemdLibs
  ];

  runtimeDependencies = [
    libglvnd
    libnotify
    libpulseaudio
    libsecret
    libxcursor
    pipewire
    vulkan-loader
    wayland
  ];

  dontConfigure = true;

  dontBuild = true;

  dontStrip = true;

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x "$src" .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib $out/bin $out/share
    cp -a opt/Antigravity $out/lib/antigravity
    if [ -d usr/share/applications ]; then
      cp -a usr/share/applications $out/share/
    fi
    if [ -d usr/share/icons ]; then
      cp -a usr/share/icons $out/share/
    fi
    if [ -d usr/share/pixmaps ]; then
      cp -a usr/share/pixmaps $out/share/
    fi

    # Disable built-in deb updater and drop Ubuntu AppArmor profile and setuid helper
    rm -f $out/lib/antigravity/chrome-sandbox \
      $out/lib/antigravity/resources/package-type \
      $out/lib/antigravity/resources/app-update.yml \
      $out/lib/antigravity/resources/apparmor-profile

    for desktop in $out/share/applications/*.desktop; do
      if [ -f "$desktop" ]; then
        sed -i -E 's|^Exec=/opt/Antigravity/antigravity(-app)?|Exec=antigravity|' "$desktop"
      fi
    done

    makeWrapper $out/lib/antigravity/antigravity-app $out/bin/antigravity \
      --prefix XDG_DATA_DIRS : "$GSETTINGS_SCHEMAS_PATH:${adwaita-icon-theme}/share" \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]} \
      --add-flags "''${NIXOS_OZONE_WL:+''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"

    ln -s antigravity $out/bin/antigravity-app

    runHook postInstall
  '';

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "Google Antigravity agent-first desktop app";
    homepage = "https://antigravity.google/product/antigravity-2";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "antigravity";
  };
})
