{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  copyDesktopItems,
  makeDesktopItem,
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
  libayatana-appindicator,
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
    x86_64-linux = {
      feed = "x64";
      deb = "amd64";
    };
    aarch64-linux = {
      feed = "arm64";
      deb = "arm64";
    };
  };

  system = stdenv.hostPlatform.system;
  platform = platformMap.${system} or (throw "grok-bot: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-tFzBNfhmYqe9VpAhNe1MFbMYOkgiaL0jUkzhJYYJ90A=";
    aarch64-linux = "sha256-xGtPA6LS3NNjiPQkvTtbKBbncSCRyvVV1jGZHf7F57Y=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "grok-bot";
  version = "1.15.1-09441e5c0e28313d0bb280cd4c7a2658e9d1916b";

  src =
    let
      parts = lib.splitString "-" finalAttrs.version;
      ver = builtins.elemAt parts 0;
      commit = builtins.elemAt parts 1;
    in
    fetchurl {
      url = "https://downloads.cursor.com/grokbot/stable/${commit}/linux/${platform.feed}/grok-bot_${ver}_${platform.deb}.deb";
      hash = hashes.${system};
    };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
    copyDesktopItems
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
    libayatana-appindicator
    libglvnd
    libnotify
    libpulseaudio
    libsecret
    libxcursor
    pipewire
    vulkan-loader
    wayland
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "grok-bot";
      desktopName = "Grok Bot";
      genericName = "AI Assistant";
      comment = "AI teammates that finish the work";
      exec = "grok-bot %U";
      icon = "grok-bot";
      categories = [ "Development" ];
      startupNotify = true;
      startupWMClass = "grok-bot";
      mimeTypes = [
        "x-scheme-handler/grokbot"
        "x-scheme-handler/sand"
      ];
    })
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
    cp -a "opt/Grok Bot" $out/lib/grok-bot
    if [ -d usr/share/icons ]; then
      cp -a usr/share/icons $out/share/
    fi
    if [ -d usr/share/pixmaps ]; then
      cp -a usr/share/pixmaps $out/share/
    fi

    rm -f $out/lib/grok-bot/chrome-sandbox

    makeWrapper $out/lib/grok-bot/grok-bot $out/bin/grok-bot \
      --prefix XDG_DATA_DIRS : "$GSETTINGS_SCHEMAS_PATH:${adwaita-icon-theme}/share" \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]} \
      --add-flags "''${NIXOS_OZONE_WL:+''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"

    runHook postInstall
  '';

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "Grok Bot desktop agent";
    homepage = "https://x.ai/bot";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "grok-bot";
  };
})
