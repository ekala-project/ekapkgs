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
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gsettings-desktop-schemas,
  gtk3,
  gtk4,
  libdrm,
  libgbm,
  libglvnd,
  libnotify,
  libpulseaudio,
  libsecret,
  libva,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxkbcommon,
  libxml2,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxshmfence,
  libxtst,
  nspr,
  nss,
  pango,
  pciutils,
  pipewire,
  systemdLibs,
  vulkan-loader,
  wayland,
  xdg-utils,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "microsoft-edge";
  version = "159.0.4402.72-1";

  src = fetchurl {
    url = "https://packages.microsoft.com/repos/edge/pool/main/m/microsoft-edge-stable/microsoft-edge-stable_${finalAttrs.version}_amd64.deb";
    hash = "sha256-HLb/Q9a7nLOINTobyQWgTHWLyyKoKq5ufxzvXtjhWeo=";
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
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gsettings-desktop-schemas
    gtk3
    gtk4
    libdrm
    libgbm
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxi
    libxkbcommon
    libxml2
    libxrandr
    libxrender
    libxscrnsaver
    libxshmfence
    libxtst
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
    (lib.getLib libva)
    libxcursor
    pciutils
    pipewire
    vulkan-loader
    wayland
  ];

  autoPatchelfIgnoreMissingDeps = [
    "libQt5Core.so.5"
    "libQt5Gui.so.5"
    "libQt5Widgets.so.5"
    "libQt6Core.so.6"
    "libQt6Gui.so.6"
    "libQt6Widgets.so.6"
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

    mkdir -p $out/lib $out/bin $out/share
    cp -a opt/microsoft/msedge $out/lib/microsoft-edge
    if [ -d usr/share/applications ]; then
      cp -a usr/share/applications $out/share/
    fi
    if [ -d usr/share/man ]; then
      cp -a usr/share/man $out/share/
    fi

    rm -f $out/lib/microsoft-edge/msedge-sandbox $out/lib/microsoft-edge/cron/microsoft-edge

    for size in 16 24 32 48 64 128 256; do
      if [ -f "$out/lib/microsoft-edge/product_logo_''${size}.png" ]; then
        install -Dm644 "$out/lib/microsoft-edge/product_logo_''${size}.png" \
          "$out/share/icons/hicolor/''${size}x''${size}/apps/microsoft-edge.png"
      fi
    done

    for desktop in $out/share/applications/*.desktop; do
      if [ -f "$desktop" ]; then
        sed -i -E 's|/usr/bin/microsoft-edge-stable|microsoft-edge-stable|g' "$desktop"
      fi
    done

    makeWrapper $out/lib/microsoft-edge/msedge $out/bin/microsoft-edge-stable \
      --prefix XDG_DATA_DIRS : "$GSETTINGS_SCHEMAS_PATH:${adwaita-icon-theme}/share" \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]} \
      --add-flags "''${NIXOS_OZONE_WL:+''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"

    ln -s microsoft-edge-stable $out/bin/microsoft-edge

    runHook postInstall
  '';

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "Web browser from Microsoft (stable channel)";
    homepage = "https://www.microsoft.com/en-us/edge";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "microsoft-edge-stable";
  };
})
