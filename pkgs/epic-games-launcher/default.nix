{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  wrapGAppsHook3,
  buildFHSEnv,
  cairo,
  dbus,
  gdk-pixbuf,
  glib,
  glib-networking,
  gsettings-desktop-schemas,
  gstreamer,
  gtk3,
  libayatana-appindicator,
  libGL,
  libsoup_3,
  libx11,
  libxi,
  webkitgtk_4_1,
  extraPkgs ? pkgs: [ ],
}:

let
  pname = "epic-games-launcher";
  version = "0.139.0+g4a988bb";

  src = fetchurl {
    url = "https://content-download-egs.distro.on.epicgames.com/Builds/EGLv2/${
      lib.replaceStrings [ "+" ] [ "%2B" ] version
    }/Linux/EpicGamesLauncher-x86_64.deb";
    hash = "sha256-9pkGu0u60zAeh328FZ4/CwfV0SvFeRVztNmXx9qByXM=";
  };

  meta = {
    description = "Desktop client for the Epic Games Store";
    homepage = "https://launcher.epicgames.com/";
    license = lib.licenses.unfree;
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };

  unwrapped = stdenv.mkDerivation {
    pname = "${pname}-unwrapped";
    inherit version src;
    meta = meta // {
      mainProgram = "EpicGamesLauncher";
    };

    nativeBuildInputs = [
      dpkg
      autoPatchelfHook
      wrapGAppsHook3
    ];

    buildInputs = [
      cairo
      dbus
      gdk-pixbuf
      glib
      glib-networking
      gsettings-desktop-schemas
      gstreamer.plugins-base
      gstreamer.plugins-good
      gstreamer.plugins-bad
      gstreamer.libav
      gtk3
      libsoup_3
      libx11
      stdenv.cc.cc.lib
      webkitgtk_4_1
    ];

    runtimeDependencies = [
      libayatana-appindicator
      libGL
      libxi
    ];

    dontStrip = true;
    dontConfigure = true;
    dontBuild = true;

    unpackPhase = ''
      runHook preUnpack
      dpkg --fsys-tarfile "$src" | tar -x
      runHook postUnpack
    '';

    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      cp -r usr/{bin,lib,share} "$out/"
      substituteInPlace "$out/share/applications/epic-games-launcher.desktop" \
        --replace-fail 'Exec=EpicGamesLauncher' 'Exec=epic-games-launcher'
      runHook postInstall
    '';
  };
in
# GE-Proton runs in a Linux filesystem hierarchy and uses Python from PATH.
# Its WoW64 mode only needs the 64-bit host libraries.
buildFHSEnv {
  inherit pname version meta;

  targetPkgs =
    pkgs:
    (with pkgs; [
      python3
      xrandr
      SDL2
      libxcomposite
      libxxf86vm
      libgcrypt
      libglvnd
      libdrm
      libgbm
      libva
      vulkan-loader
      xdg-utils
    ])
    ++ extraPkgs pkgs;

  profile = ''
    export EGL_DISABLE_SELF_UPDATE=1
    export PROTON_USE_WOW64=1
  '';

  privateTmp = false;

  runScript = "${unwrapped}/bin/EpicGamesLauncher";

  extraInstallCommands = ''
    ln -s ${unwrapped}/share "$out/share"
  '';

  passthru = {
    inherit src unwrapped;
    ekapkgs-update.update-script = toString ./list-versions.sh;
  };
}
