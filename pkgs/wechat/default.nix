{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  dpkg,
  makeShellWrapper,
  wrapGAppsHook3,
  alsa-lib,
  at-spi2-core,
  bzip2,
  cairo,
  cups,
  dbus,
  expat,
  fontconfig,
  glib,
  gtk3,
  libgbm,
  libglvnd,
  libice,
  libjack2,
  libpulseaudio,
  libredirect,
  libsecret,
  libsm,
  libx11,
  libxcb,
  libxcb-keysyms,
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
  util-linuxMinimal,
  wayland,
  which,
  xdg-utils,
  xkeyboard-config,
  zlib,
}:

let
  system = stdenv.hostPlatform.system;
  arch =
    {
      x86_64-linux = "x86_64";
      aarch64-linux = "arm64";
    }
    .${system} or (throw "wechat: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-1bIcbiEYaliywv1BcSpO+Q+UUnNZMaa4UA6FxbCROws=";
    aarch64-linux = "sha256-ue4SukF/9ohA1XAg73AUq7I8e09MAM6AdnKxAMkLyFM=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "wechat";
  version = "4.1.13.29";

  # Tencent publishes each release at the same URL. Check the Debian
  # control record as well as the fixed-output hash when updating.
  src = fetchurl {
    name = "wechat-${finalAttrs.version}-${arch}.deb";
    url = "https://dldir1v6.qq.com/weixin/Universal/Linux/WeChatLinux_${arch}.deb";
    hash = hashes.${system};
  };

  nativeBuildInputs = [
    autoPatchelfHook
    dpkg
    makeShellWrapper
    wrapGAppsHook3
  ];

  buildInputs = [
    alsa-lib
    at-spi2-core
    bzip2
    cairo
    cups
    dbus
    expat
    fontconfig
    glib
    gtk3
    libgbm
    libglvnd
    libice
    libjack2
    libpulseaudio
    libsm
    libx11
    libxcb
    libxcb-keysyms
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    nspr
    nss
    pango
    pipewire
    stdenv.cc.cc.lib
    systemdLibs
    wayland
    zlib
  ];

  runtimeDependencies = [
    alsa-lib
    gtk3
    libglvnd
    libpulseaudio
    libsecret
    libxcursor
    pciutils
    pipewire
    systemdLibs
    wayland
  ];

  dontWrapGApps = true;

  dontStrip = true;

  dontBuild = true;

  unpackPhase = ''
    runHook preUnpack
    test "$(dpkg-deb -f "$src" Version)" = "$version"
    # The embedded browser includes a setuid helper. Discard special permissions.
    dpkg-deb --fsys-tarfile "$src" | tar --extract --no-same-permissions
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin"
    cp -r opt "$out/"
    cp -r usr/share "$out/"

    substituteInPlace "$out/share/applications/wechat.desktop" \
      --replace-fail "/usr/bin/wechat" "wechat" \
      --replace-fail "Icon=/usr/share/icons/hicolor/512x512/apps/wechat.png" "Icon=wechat"
    substituteInPlace "$out/share/applications/com.tencent.wechatappex.desktop" \
      --replace-fail "/opt/wechat/RadiumWMPF/runtime/WeChatAppEx" "$out/opt/wechat/RadiumWMPF/runtime/WeChatAppEx"

    runHook postInstall
  '';

  preFixup = ''
    makeShellWrapper "$out/opt/wechat/wechat" "$out/bin/wechat" \
      "''${gappsWrapperArgs[@]}" \
      --suffix PATH : "${
        lib.makeBinPath [
          dbus
          glib
          which
          xdg-utils
        ]
      }" \
      --prefix LD_PRELOAD : "${lib.getLib libredirect}/lib/libredirect.so" \
      --prefix NIX_REDIRECTS : "/usr/bin/lsblk=${lib.getExe' util-linuxMinimal "lsblk"}" \
      --set XKB_CONFIG_ROOT "${xkeyboard-config}/share/X11/xkb" \
      --set XLOCALEDIR "${libx11}/share/X11/locale" \
      --set-default QT_AUTO_SCREEN_SCALE_FACTOR 1 \
      --run '
        if [ -z "''${QT_QPA_PLATFORM:-}" ]; then
          if [ -n "''${WAYLAND_DISPLAY:-}" ] || [ "''${XDG_SESSION_TYPE:-}" = wayland ]; then
            export QT_QPA_PLATFORM=wayland
          else
            export QT_QPA_PLATFORM=xcb
          fi
        fi
        case "$QT_QPA_PLATFORM" in
          wayland*) export QT_IM_MODULE="''${QT_IM_MODULE:-text-input-unstable-v3}" ;;
          xcb*)
            case "''${XMODIFIERS:-}" in
              *@im=fcitx*)
                export QT_IM_MODULE="''${QT_IM_MODULE:-fcitx}"
                export GTK_IM_MODULE="''${GTK_IM_MODULE:-fcitx}"
                ;;
              *@im=ibus*)
                export QT_IM_MODULE="''${QT_IM_MODULE:-ibus}"
                export GTK_IM_MODULE="''${GTK_IM_MODULE:-ibus}"
                export IBUS_USE_PORTAL="''${IBUS_USE_PORTAL:-1}"
                ;;
            esac
            ;;
        esac
      '
  '';

  postFixup = ''
    # The embedded browser loads GL dynamically and needs its own FFmpeg
    # ABI rather than the other libffmpeg.so distributed with VLC.
    runtime="$out/opt/wechat/RadiumWMPF/runtime"
    patchelf --add-needed "${libglvnd}/lib/libGL.so.1" \
      --add-needed "${libglvnd}/lib/libEGL.so.1" \
      --replace-needed libffmpeg.so "$runtime/libffmpeg.so" "$runtime/WeChatAppEx"
  '';

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "Messaging and calling client for Linux";
    homepage = "https://linux.weixin.qq.com/en";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "wechat";
  };
})
