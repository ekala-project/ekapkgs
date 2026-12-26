{
  lib,
  fetchurl,
  appimageTools,
}:

let
  pname = "moonlight-qt";
  version = "6.2.0";

  src = fetchurl {
    url = "https://github.com/moonlight-stream/moonlight-qt/releases/download/v${version}/Moonlight-${version}-x86_64.AppImage";
    hash = "sha256-eHsNy9Qq6QYg52+41318RBumRzqRwtf8Og/CRm+ZJDc=";
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    ln -s $out/bin/${pname} $out/bin/moonlight

    if [ -f ${appimageContents}/com.moonlight_stream.Moonlight.desktop ]; then
      install -Dm444 ${appimageContents}/com.moonlight_stream.Moonlight.desktop \
        $out/share/applications/com.moonlight_stream.Moonlight.desktop
      sed -i -E 's|^Exec=.*|Exec=moonlight-qt %U|' \
        $out/share/applications/com.moonlight_stream.Moonlight.desktop
    fi

    if [ -d ${appimageContents}/usr/share/icons ]; then
      mkdir -p $out/share
      cp -r ${appimageContents}/usr/share/icons $out/share/
    elif [ -f ${appimageContents}/moonlight.svg ]; then
      install -Dm444 ${appimageContents}/moonlight.svg \
        $out/share/icons/hicolor/scalable/apps/moonlight.svg
    fi
  '';

  meta = {
    description = "GameStream client for Sunshine and NVIDIA GameStream";
    homepage = "https://moonlight-stream.org/";
    changelog = "https://github.com/moonlight-stream/moonlight-qt/releases/tag/v${version}";
    license = lib.licenses.gpl3Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "moonlight-qt";
  };
}
