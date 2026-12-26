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
  libayatana-appindicator,
  libdrm,
  libgbm,
  libglvnd,
  libnotify,
  libpulseaudio,
  librsvg,
  libsecret,
  libsoup_3,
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
  openssl,
  pango,
  pipewire,
  sqlite,
  systemdLibs,
  vulkan-loader,
  wayland,
  webkitgtk_4_1,
  xdg-utils,
}:

let
  platformMap = {
    x86_64-linux = "amd64";
    aarch64-linux = "arm64";
  };

  system = stdenv.hostPlatform.system;
  debArch = platformMap.${system} or (throw "opencode-desktop: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-8yjzycZlOgNwX14uuWLpgZgYPzMggWq+EzzZyLlLDQ4=";
    aarch64-linux = "sha256-zFci+ofuaq3Wyrn4KQW3Qh8kCSYezpv1h9VFu5P0/8U=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "opencode-desktop";
  version = "2.6.7";

  src = fetchurl {
    url = "https://github.com/anomalyco/opencode/releases/download/v${finalAttrs.version}/opencode-desktop-linux-${debArch}.deb";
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
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gsettings-desktop-schemas
    gtk3
    libayatana-appindicator
    libdrm
    libgbm
    libglvnd
    librsvg
    libsoup_3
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
    openssl
    pango
    sqlite
    stdenv.cc.cc.lib
    systemdLibs
    webkitgtk_4_1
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

    mkdir -p $out/lib/opencode-desktop $out/bin $out/share
    install -Dm755 usr/bin/opencode $out/lib/opencode-desktop/opencode-desktop
    cp -a usr/share/applications usr/share/icons $out/share/

    makeWrapper $out/lib/opencode-desktop/opencode-desktop $out/bin/opencode-desktop \
      --prefix XDG_DATA_DIRS : "$GSETTINGS_SCHEMAS_PATH:${adwaita-icon-theme}/share" \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]} \
      --add-flags "''${NIXOS_OZONE_WL:+''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"

    for desktop in $out/share/applications/*.desktop; do
      if [ -f "$desktop" ]; then
        sed -i -E 's|^Exec=.*|Exec=opencode-desktop %u|' "$desktop"
      fi
    done

    runHook postInstall
  '';

  meta = {
    description = "Desktop application for the OpenCode AI coding agent";
    homepage = "https://opencode.ai";
    changelog = "https://github.com/anomalyco/opencode/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "opencode-desktop";
  };
})
