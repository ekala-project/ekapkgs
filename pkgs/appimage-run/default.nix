{
  lib,
  appimageTools,
  buildFHSEnv,
  makeDesktopItem,
  extraPkgs ? pkgs: [ ],
}:

let
  inherit (appimageTools) defaultFhsEnvArgs;
  desktopItem = makeDesktopItem {
    name = "appimage-run";
    desktopName = "AppImage Runner";
    exec = "appimage-run %f";
    noDisplay = true;
    mimeTypes = [
      "application/vnd.appimage"
      "application/x-iso9660-appimage"
    ];
    categories = [ "Utility" ];
  };
in
buildFHSEnv (
  defaultFhsEnvArgs
  // {
    pname = "appimage-run";
    version = "0";

    # Supply the desktop dependencies missing from the corepkgs FHS environment.
    targetPkgs =
      pkgs:
      defaultFhsEnvArgs.targetPkgs pkgs
      ++ (with pkgs; [
        appimageTools.appimage-exec
        at-spi2-core
        gsettings-desktop-schemas
        gtk3
        hicolor-icon-theme
        libpulseaudio
        libxcomposite
        libxcursor
        libxdamage
        libxinerama
        libxscrnsaver
        libxtst
        xdg-user-dirs
        xdg-utils
        xrandr
        zenity
      ])
      ++ extraPkgs pkgs;

    runScript = "appimage-exec.sh";

    extraInstallCommands = ''
      cp -r ${desktopItem}/share "$out/"
    '';

    passthru.ekapkgs-update.skip = true;

    meta = {
      description = "Run AppImages in a Linux filesystem hierarchy";
      homepage = "https://appimage.org/";
      license = lib.licenses.mit;
      mainProgram = "appimage-run";
      platforms = lib.platforms.linux;
    };
  }
)
