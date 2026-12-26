{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  adwaita-icon-theme,
  at-spi2-core,
  cairo,
  fontconfig,
  gdk-pixbuf,
  glib,
  gsettings-desktop-schemas,
  gtk3,
  libayatana-appindicator,
  libepoxy,
  libglvnd,
  pango,
  xdg-utils,
}:

let
  platformMap = {
    x86_64-linux = "x86-64";
    aarch64-linux = "arm-64";
  };

  system = stdenv.hostPlatform.system;
  debArch = platformMap.${system} or (throw "localsend: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-GLWXOzMhRLdUcPGijVEyHaM7ppjihiESJv5SeKAYHvg=";
    aarch64-linux = "sha256-3g0D+l0A0naQCcufVFfiW7Umi0unIctVMnupZRhNYJU=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "localsend";
  version = "1.19.1";

  src = fetchurl {
    url = "https://github.com/localsend/localsend/releases/download/v${finalAttrs.version}/LocalSend-${finalAttrs.version}-linux-${debArch}.deb";
    hash = hashes.${system};
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    adwaita-icon-theme
    at-spi2-core
    cairo
    fontconfig
    gdk-pixbuf
    glib
    gsettings-desktop-schemas
    gtk3
    libayatana-appindicator
    libepoxy
    libglvnd
    pango
    stdenv.cc.cc.lib
  ];

  autoPatchelfIgnoreMissingDeps = [ "libjvm.so" ];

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

    mkdir -p $out/lib/localsend $out/bin $out/share
    if [ -d opt/localsend_app ]; then
      cp -a opt/localsend_app/. $out/lib/localsend/
    elif [ -d usr/share/localsend_app ]; then
      cp -a usr/share/localsend_app/. $out/lib/localsend/
    fi
    if [ -d usr/share/applications ]; then
      cp -a usr/share/applications $out/share/
    fi
    if [ -d usr/share/icons ]; then
      cp -a usr/share/icons $out/share/
    fi
    if [ -d usr/share/pixmaps ]; then
      cp -a usr/share/pixmaps $out/share/
    fi

    for desktop in $out/share/applications/*.desktop; do
      if [ -f "$desktop" ]; then
        sed -i -E 's|^Exec=.*|Exec=localsend_app %U|' "$desktop"
      fi
    done

    makeWrapper $out/lib/localsend/localsend_app $out/bin/localsend_app \
      --prefix XDG_DATA_DIRS : "$GSETTINGS_SCHEMAS_PATH:${adwaita-icon-theme}/share" \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]}

    ln -s localsend_app $out/bin/localsend

    runHook postInstall
  '';

  preFixup = ''
    if [ -d $out/lib/localsend/lib ]; then
      addAutoPatchelfSearchPath $out/lib/localsend/lib
    fi
  '';

  meta = {
    description = "Open-source cross-platform alternative to AirDrop";
    homepage = "https://localsend.org";
    changelog = "https://github.com/localsend/localsend/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "localsend_app";
  };
})
