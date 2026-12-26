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
  libcap_ng,
  libdrm,
  libgbm,
  libglvnd,
  libnotify,
  libpulseaudio,
  libseccomp,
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
  libxtst,
  nspr,
  nss,
  pango,
  pipewire,
  systemdLibs,
  util-linux,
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
  debArch = platformMap.${system} or (throw "claude-desktop: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-tBgsN6OKmKSLSODVePSlr5fsaZT53FkKNIfuDsQnaoI=";
    aarch64-linux = "sha256-cgl464rlQfIKla+iNdq66eW9p1ESd1v525/yB5ScqUg=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "claude-desktop";
  version = "20.3155.1";

  src = fetchurl {
    url = "https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/claude-desktop/claude-desktop_${finalAttrs.version}_${debArch}.deb";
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
    libcap_ng
    libdrm
    libgbm
    libseccomp
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    libxtst
    nspr
    nss
    pango
    pipewire
    stdenv.cc.cc.lib
    systemdLibs
    util-linux
  ];

  runtimeDependencies = [
    libglvnd
    libnotify
    libpulseaudio
    libsecret
    libxcursor
    vulkan-loader
    wayland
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
    cp -a usr/lib/claude-desktop $out/lib/claude-desktop
    if [ -d usr/share/applications ]; then
      cp -a usr/share/applications $out/share/
    fi
    if [ -d usr/share/icons ]; then
      cp -a usr/share/icons $out/share/
    fi
    if [ -d usr/share/pixmaps ]; then
      cp -a usr/share/pixmaps $out/share/
    fi

    rm -f $out/lib/claude-desktop/chrome-sandbox

    for desktop in $out/share/applications/*.desktop; do
      if [ -f "$desktop" ]; then
        sed -i -E 's|^Exec=.*|Exec=claude-desktop %U|' "$desktop"
      fi
    done

    makeWrapper $out/lib/claude-desktop/claude-desktop $out/bin/claude-desktop \
      --prefix XDG_DATA_DIRS : "$GSETTINGS_SCHEMAS_PATH:${adwaita-icon-theme}/share" \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]} \
      --add-flags "''${NIXOS_OZONE_WL:+''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"

    runHook postInstall
  '';

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "Official Claude desktop app with Claude Code";
    homepage = "https://claude.ai";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "claude-desktop";
  };
})
