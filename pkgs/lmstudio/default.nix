{
  lib,
  stdenv,
  fetchurl,
  appimageTools,
  makeDesktopItem,
}:

let
  pname = "lmstudio";
  version = "0.4.32-3";

  platformMap = {
    x86_64-linux = "x64";
    aarch64-linux = "arm64";
  };

  system = stdenv.hostPlatform.system;
  arch = platformMap.${system} or (throw "lmstudio: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-ljcWLzNsWe2NJCwe7ka80iaVucglQMTU7v056bF+BKU=";
    aarch64-linux = "sha256-eHi/uFd7BV+51Lg0Q/CY+AZebHVATpNps7hY7B3dEC8=";
  };

  src = fetchurl {
    url = "https://installers.lmstudio.ai/linux/${arch}/${version}/LM-Studio-${version}-${arch}.AppImage";
    hash = hashes.${system};
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };

  desktopItem = makeDesktopItem {
    name = "ai.elementlabs.lmstudio";
    desktopName = "LM Studio";
    genericName = "Large Language Model Studio";
    comment = "Discover, download, and run local LLMs";
    exec = "lm-studio %U";
    icon = "lm-studio";
    categories = [ "Development" ];
    startupNotify = true;
    startupWMClass = "ai.elementlabs.lmstudio";
    mimeTypes = [ "x-scheme-handler/lmstudio" ];
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    ln -s $out/bin/${pname} $out/bin/lm-studio

    install -Dm444 ${desktopItem}/share/applications/ai.elementlabs.lmstudio.desktop \
      $out/share/applications/ai.elementlabs.lmstudio.desktop

    if [ -d ${appimageContents}/usr/share/icons ]; then
      mkdir -p $out/share
      cp -r ${appimageContents}/usr/share/icons $out/share/
    elif [ -f ${appimageContents}/lm-studio.png ]; then
      install -Dm444 ${appimageContents}/lm-studio.png \
        $out/share/icons/hicolor/512x512/apps/lm-studio.png
    fi
  '';

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "Desktop application for discovering, downloading, and running local LLMs";
    homepage = "https://lmstudio.ai";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "lm-studio";
  };
}
