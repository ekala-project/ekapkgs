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
  libva,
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
  pciutils,
  pipewire,
  systemdLibs,
  vulkan-loader,
  wayland,
  xdg-utils,
}:

let
  platformMap = {
    x86_64-linux = "amd64";
    aarch64-linux = "arm64";
  };

  system = stdenv.hostPlatform.system;
  debArch = platformMap.${system} or (throw "amp-desktop: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-CuUWh+MEQeX4DLRgbZ75Hw0xxo/x9N4o+F80nX/Cfms=";
    aarch64-linux = "sha256-usgmP0dsGAvIABcPKVapA8UnxMIhdZnmoZbP+/naLOY=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "amp-desktop";
  version = "0.1.29970721";

  src = fetchurl {
    url = "https://static.ampcode.com/linux/${finalAttrs.version}/amp-desktop-${finalAttrs.version}-${debArch}.deb";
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
    (lib.getLib libva)
    pciutils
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
    cp -a opt/amp $out/lib/amp-desktop
    cp -a usr/share/icons usr/share/applications $out/share/

    rm -f $out/lib/amp-desktop/chrome-sandbox
    ln -sf ${lib.getLib vulkan-loader}/lib/libvulkan.so.1 $out/lib/amp-desktop/libvulkan.so.1

    substituteInPlace $out/share/applications/amp-desktop.desktop \
      --replace-fail "/opt/amp/amp-desktop" "amp-desktop"

    makeWrapper $out/lib/amp-desktop/amp-desktop $out/bin/amp-desktop \
      --prefix XDG_DATA_DIRS : "$GSETTINGS_SCHEMAS_PATH:${adwaita-icon-theme}/share" \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]} \
      --add-flags "''${NIXOS_OZONE_WL:+''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"

    runHook postInstall
  '';

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "Amp, the frontier coding agent, as a desktop app";
    homepage = "https://ampcode.com";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "amp-desktop";
  };
})
