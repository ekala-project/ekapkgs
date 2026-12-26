{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  dbus,
  fontconfig,
  glib,
  libdrm,
  libglvnd,
  libpulseaudio,
  libx11,
  libxcb,
  libxcb-cursor,
  libxcb-image,
  libxcb-keysyms,
  libxcb-render-util,
  libxcb-util,
  libxcb-wm,
  libxkbcommon,
  pipewire,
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
  debArch = platformMap.${system} or (throw "ladybird: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-4cEJ4XG0gj5sN4ftEV4phZDUSjMlmKisKra/2hpowkI=";
    aarch64-linux = "sha256-CiEztP6EvKVXtj5hD+V9pg7XqQYmG7ioiwVYQ66MNio=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "ladybird";
  version = "2026.52.0-1";

  src = fetchurl {
    url = "https://apt.ladybird.org/pool/main/l/ladybird/ladybird_${finalAttrs.version}~ubuntu24.04_${debArch}.deb";
    hash = hashes.${system};
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    dbus
    fontconfig
    glib
    libdrm
    libglvnd
    libpulseaudio
    libx11
    libxcb
    libxcb-cursor
    libxcb-image
    libxcb-keysyms
    libxcb-render-util
    libxcb-util
    libxcb-wm
    libxkbcommon
    pipewire
    stdenv.cc.cc.lib
    vulkan-loader
    wayland
  ];

  autoPatchelfIgnoreMissingDeps = [
    "libGLES_CM.so.1"
    "libsteam_api.so"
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
    cp -a opt/ladybird $out/lib/ladybird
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
        sed -i -E 's|^Exec=.*|Exec=ladybird %u|' "$desktop"
      fi
    done

    makeWrapper $out/lib/ladybird/bin/ladybird $out/bin/ladybird \
      --set QT_PLUGIN_PATH "$out/lib/ladybird/Qt6/plugins" \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]}

    ln -s ladybird $out/bin/Ladybird

    runHook postInstall
  '';

  preFixup = ''
    addAutoPatchelfSearchPath $out/lib/ladybird/lib
  '';

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "Truly independent web browser";
    homepage = "https://ladybird.org";
    license = lib.licenses.bsd2;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "ladybird";
  };
})
