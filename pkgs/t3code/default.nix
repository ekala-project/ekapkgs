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
    x86_64-linux = "amd64";
    aarch64-linux = "arm64";
  };

  system = stdenv.hostPlatform.system;
  debArch = platformMap.${system} or (throw "t3code: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-F3tspzpDgyABIdnxIKbREgJ0wgPGc9b2Gw1+ONaiwMU=";
    aarch64-linux = "sha256-eq4zDfnHb1zTKiy8GsxWqZbRbPcTyoLVQZ8IURb8Kxo=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "t3code";
  version = "0.1.18";

  src = fetchurl {
    url = "https://github.com/pingdotgg/t3code/releases/download/v${finalAttrs.version}/T3-Code-${finalAttrs.version}-${debArch}.deb";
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
    libsecret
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
    cp -a "opt/T3 Code (Beta)" $out/lib/t3code
    cp -a usr/share/icons usr/share/applications $out/share/

    rm -f $out/lib/t3code/chrome-sandbox
    rm -rf $out/lib/t3code/resources/app.asar.unpacked/node_modules/@koromix/koffi-linux-*/musl_*

    for desktop in $out/share/applications/*.desktop; do
      if [ -f "$desktop" ]; then
        sed -i -E 's|^Exec=.*|Exec=t3code %U|' "$desktop"
      fi
    done

    makeWrapper $out/lib/t3code/t3code $out/bin/t3code \
      --prefix XDG_DATA_DIRS : "$GSETTINGS_SCHEMAS_PATH:${adwaita-icon-theme}/share" \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]} \
      --set-default T3CODE_DESKTOP_LAUNCHER_PATH "$out/bin/t3code" \
      --add-flags "''${NIXOS_OZONE_WL:+''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"

    runHook postInstall
  '';

  meta = {
    description = "Open-source control plane for coding agents";
    homepage = "https://t3.codes";
    changelog = "https://github.com/pingdotgg/t3code/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "t3code";
  };
})
