{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
  adwaita-icon-theme,
  alsa-lib,
  at-spi2-core,
  cairo,
  dbus,
  dbus-glib,
  ffmpeg,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gsettings-desktop-schemas,
  gtk3,
  libcanberra-gtk3,
  libdrm,
  libgbm,
  libglvnd,
  libnotify,
  libpulseaudio,
  libva,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxt,
  libxtst,
  nspr,
  nss,
  pango,
  pciutils,
  pipewire,
  speechd,
  systemdLibs,
  wayland,
  xdg-utils,
}:

let
  platformMap = {
    x86_64-linux = "x86_64";
    aarch64-linux = "aarch64";
  };

  system = stdenv.hostPlatform.system;
  arch = platformMap.${system} or (throw "zen-browser: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-QMi/jKUCfew2/aqs9FW3c9GVdoXotcYg8vXD4VxZbaQ=";
    aarch64-linux = "sha256-AoKnPZzB2Yosrt+ndh0JJdkPqGYH9BSgRICgb6Ek+1w=";
  };

  runtimeLibs = [
    alsa-lib
    dbus-glib
    ffmpeg
    gtk3
    libcanberra-gtk3
    libdrm
    libgbm
    libglvnd
    libnotify
    libpulseaudio
    (lib.getLib libva)
    libxcursor
    pciutils
    pipewire
    speechd
    systemdLibs
    wayland
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "zen-browser";
  version = "1.28b";

  src = fetchurl {
    url = "https://github.com/zen-browser/desktop/releases/download/${finalAttrs.version}/zen.linux-${arch}.tar.xz";
    hash = hashes.${system};
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
    copyDesktopItems
  ];

  buildInputs = [
    adwaita-icon-theme
    alsa-lib
    at-spi2-core
    cairo
    dbus
    dbus-glib
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gsettings-desktop-schemas
    gtk3
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxi
    libxrandr
    libxrender
    libxscrnsaver
    libxt
    libxtst
    nspr
    nss
    pango
    stdenv.cc.cc.lib
  ];

  runtimeDependencies = runtimeLibs;

  desktopItems = [
    (makeDesktopItem {
      name = "zen-browser";
      desktopName = "Zen Browser";
      genericName = "Web Browser";
      comment = "Experience tranquillity while browsing the web";
      exec = "zen-browser %u";
      icon = "zen-browser";
      categories = [
        "Network"
        "WebBrowser"
      ];
      startupNotify = true;
      startupWMClass = "zen";
      mimeTypes = [
        "text/html"
        "text/xml"
        "application/xhtml+xml"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
      ];
    })
  ];

  dontConfigure = true;

  dontBuild = true;

  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/zen-browser $out/bin
    cp -a ./* $out/lib/zen-browser/

    mkdir -p $out/lib/zen-browser/distribution
    cat > $out/lib/zen-browser/distribution/policies.json <<'EOF'
    {
      "policies": {
        "DisableAppUpdate": true
      }
    }
    EOF

    for size in 16 32 48 64 128; do
      if [ -f "$out/lib/zen-browser/browser/chrome/icons/default/default''${size}.png" ]; then
        install -Dm644 "$out/lib/zen-browser/browser/chrome/icons/default/default''${size}.png" \
          "$out/share/icons/hicolor/''${size}x''${size}/apps/zen-browser.png"
      fi
    done

    makeWrapper $out/lib/zen-browser/zen $out/bin/zen-browser \
      --prefix XDG_DATA_DIRS : "$GSETTINGS_SCHEMAS_PATH:${adwaita-icon-theme}/share" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}" \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]} \
      --set-default MOZ_ENABLE_WAYLAND 1

    ln -s zen-browser $out/bin/zen

    runHook postInstall
  '';

  passthru.ekapkgs-update.version-regex = "^([0-9]+\\.[0-9]+(?:\\.[0-9]+)*b)$";

  meta = {
    description = "Privacy-focused, Firefox-based web browser";
    homepage = "https://zen-browser.app/";
    changelog = "https://github.com/zen-browser/desktop/releases/tag/${finalAttrs.version}";
    license = lib.licenses.mpl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "zen-browser";
  };
})
