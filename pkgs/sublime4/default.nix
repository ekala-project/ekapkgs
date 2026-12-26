{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  adwaita-icon-theme,
  bzip2,
  cairo,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gsettings-desktop-schemas,
  gtk3,
  libffi,
  libglvnd,
  libpng,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxrandr,
  libxrender,
  openssl,
  pango,
  sqlite,
  wayland,
  xz,
  zlib,
}:

let
  platformMap = {
    x86_64-linux = "x64";
    aarch64-linux = "arm64";
  };

  system = stdenv.hostPlatform.system;
  arch = platformMap.${system} or (throw "sublime4: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-wVP0GNOrJrkOzOjAKoLk6WECXtemX34lBgpUV9Q+iNk=";
    aarch64-linux = "sha256-0xRmWkJy8zVRUDQyNyo0UW27WpoS3OKkcELBlC9m7nk=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "sublimetext4";
  version = "4215";

  src = fetchurl {
    url = "https://download.sublimetext.com/sublime_text_build_${finalAttrs.version}_${arch}.tar.xz";
    hash = hashes.${system};
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    adwaita-icon-theme
    bzip2
    cairo
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gsettings-desktop-schemas
    gtk3
    libffi
    libglvnd
    libpng
    libx11
    libxcb
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxrandr
    libxrender
    openssl
    pango
    sqlite
    stdenv.cc.cc.lib
    wayland
    xz
    zlib
  ];

  dontConfigure = true;

  dontBuild = true;

  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/sublime4 $out/bin $out/share/applications
    cp -a ./* $out/lib/sublime4/

    for res in 16x16 32x32 48x48 128x128 256x256; do
      if [ -f "$out/lib/sublime4/Icon/$res/sublime-text.png" ]; then
        install -Dm644 "$out/lib/sublime4/Icon/$res/sublime-text.png" \
          "$out/share/icons/hicolor/$res/apps/sublime-text.png"
      fi
    done

    install -Dm644 $out/lib/sublime4/sublime_text.desktop \
      $out/share/applications/sublime_text.desktop
    rm -f $out/lib/sublime4/sublime_text.desktop
    sed -i -E 's|/opt/sublime_text/sublime_text|subl|g' \
      $out/share/applications/sublime_text.desktop

    makeWrapper $out/lib/sublime4/sublime_text $out/bin/subl \
      --prefix XDG_DATA_DIRS : "$GSETTINGS_SCHEMAS_PATH:${adwaita-icon-theme}/share"

    ln -s subl $out/bin/sublime_text

    runHook postInstall
  '';

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "Sophisticated text editor for code, markup and prose";
    homepage = "https://www.sublimetext.com/";
    downloadPage = "https://www.sublimetext.com/download";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "subl";
  };
})
