{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  adwaita-icon-theme,
  alsa-lib,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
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
  libxscrnsaver,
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
  polkitPolicyOwners ? [ ],
}:

let
  platformMap = {
    x86_64-linux = {
      urlArch = "x86_64";
      tarArch = "x64";
    };
    aarch64-linux = {
      urlArch = "aarch64";
      tarArch = "arm64";
    };
  };

  system = stdenv.hostPlatform.system;
  platform = platformMap.${system} or (throw "_1password-gui: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-052Hgx0lTaQXqC1JByHfY85uYWCcLMVsmcqMnrcUYm8=";
    aarch64-linux = "sha256-ldwMyhk5QjO7O8rlHpCB8cf+x8eZh0LaisyCnK4G6Vw=";
  };

  policyOwners =
    if polkitPolicyOwners == [ ] then
      "unix-user:root"
    else
      lib.concatMapStringsSep " " (user: "unix-user:${user}") polkitPolicyOwners;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "1password";
  version = "8.12.50";

  src = fetchurl {
    url = "https://downloads.1password.com/linux/tar/stable/${platform.urlArch}/1password-${finalAttrs.version}.${platform.tarArch}.tar.gz";
    hash = hashes.${system};
  };

  nativeBuildInputs = [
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
    gdk-pixbuf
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
    libxscrnsaver
    libxtst
    nspr
    nss
    pango
    stdenv.cc.cc.lib
    systemdLibs
    util-linux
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

  dontConfigure = true;

  dontBuild = true;

  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/1password $out/bin $out/share/applications $out/share/polkit-1/actions
    cp -a ./* $out/share/1password/

    for res in 32x32 64x64 256x256 512x512; do
      if [ -f "$out/share/1password/resources/icons/hicolor/$res/apps/1password.png" ]; then
        install -Dm644 "$out/share/1password/resources/icons/hicolor/$res/apps/1password.png" \
          "$out/share/icons/hicolor/$res/apps/1password.png"
      fi
    done

    install -Dm644 $out/share/1password/resources/com.onepassword.OnePassword.desktop \
      $out/share/applications/1password.desktop
    sed -i -E 's|^Exec=.*|Exec=1password %U|' $out/share/applications/1password.desktop

    substitute $out/share/1password/com.1password.1Password.policy.tpl \
      $out/share/polkit-1/actions/com.1password.1Password.policy \
      --replace-fail "\''${POLICY_OWNERS}" "${policyOwners}"

    rm -f $out/share/1password/chrome-sandbox \
      $out/share/1password/com.1password.1Password.policy \
      $out/share/1password/com.1password.1Password.policy.tpl \
      $out/share/1password/install_biometrics_policy.sh \
      $out/share/1password/resources/com.onepassword.OnePassword.desktop
    rm -rf $out/share/1password/resources/icons

    makeWrapper $out/share/1password/1password $out/bin/1password \
      --prefix XDG_DATA_DIRS : "$GSETTINGS_SCHEMAS_PATH:${adwaita-icon-theme}/share" \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]} \
      --add-flags "''${NIXOS_OZONE_WL:+''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}"

    runHook postInstall
  '';

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "Multi-platform password manager";
    homepage = "https://1password.com/";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "1password";
  };
})
