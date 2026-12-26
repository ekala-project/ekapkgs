{
  lib,
  stdenv,
  fetchurl,
  appimageTools,
}:

let
  pname = "prismlauncher";
  version = "12.0.0";

  platformMap = {
    x86_64-linux = "x86_64";
    aarch64-linux = "aarch64";
  };

  system = stdenv.hostPlatform.system;
  arch = platformMap.${system} or (throw "prismlauncher: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-JywKMnioA13T/O6dwSR4PMJ9TIufggaEcEA0sHhraGM=";
    aarch64-linux = "sha256-Cp5auyhpFV92+aVMJyWTgWcQ10fuKTnEOE9jxXBrmk0=";
  };

  src = fetchurl {
    url = "https://github.com/PrismLauncher/PrismLauncher/releases/download/${version}/PrismLauncher-Linux-${arch}.AppImage";
    hash = hashes.${system};
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -Dm444 ${appimageContents}/org.prismlauncher.PrismLauncher.desktop \
      $out/share/applications/org.prismlauncher.PrismLauncher.desktop
    substituteInPlace $out/share/applications/org.prismlauncher.PrismLauncher.desktop \
      --replace-fail 'Exec=prismlauncher' 'Exec=prismlauncher'

    if [ -d ${appimageContents}/usr/share/icons ]; then
      mkdir -p $out/share
      cp -r ${appimageContents}/usr/share/icons $out/share/
    elif [ -f ${appimageContents}/org.prismlauncher.PrismLauncher.svg ]; then
      install -Dm444 ${appimageContents}/org.prismlauncher.PrismLauncher.svg \
        $out/share/icons/hicolor/scalable/apps/org.prismlauncher.PrismLauncher.svg
    fi
  '';

  meta = {
    description = "Free, open source launcher for Minecraft";
    homepage = "https://prismlauncher.org/";
    changelog = "https://github.com/PrismLauncher/PrismLauncher/releases/tag/${version}";
    license = lib.licenses.gpl3Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "prismlauncher";
  };
}
