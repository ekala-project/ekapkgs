{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  desktop-file-utils,
  patchelf,
  python3,
  dbus,
  libglvnd,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  libxrender,
  vulkan-loader,
  wayland,
  xdg-utils,
  zlib,
}:

let
  platformMap = {
    x86_64-linux = "x86_64-linux";
    aarch64-linux = "aarch64-linux";
  };

  system = stdenv.hostPlatform.system;
  platform = platformMap.${system} or (throw "rawmakase: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-5/DA183DAAQH8IEaPLzNlKcpWc0Zr5WRJQR6CFagAVY=";
    aarch64-linux = "sha256-SH3oM5xhyUAAHEChvCwM/+eD/DjJiCEekJ2RCZRJdjI=";
  };

  runtimeLibs = [
    dbus
    libglvnd
    libx11
    libxcb
    libxcursor
    libxi
    libxkbcommon
    libxrandr
    libxrender
    vulkan-loader
    wayland
    zlib
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "rawmakase";
  version = "0.14.0";

  src = fetchurl {
    url = "https://github.com/pch/rawmakase/releases/download/v${finalAttrs.version}/rawmakase-${finalAttrs.version}-${platform}.tar.gz";
    hash = hashes.${system};
  };

  sourceRoot = "usr";

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [ stdenv.cc.cc.lib ];

  runtimeDependencies = map lib.getLib runtimeLibs;

  appendRunpaths = [ "$ORIGIN" ];

  dontConfigure = true;

  dontBuild = true;

  dontStrip = true;

  installPhase = ''
    runHook preInstall

    install -dm755 "$out/bin" "$out/lib/rawmakase"
    cp -a --no-preserve=ownership lib/rawmakase/. "$out/lib/rawmakase/"
    chmod 0755 "$out/lib/rawmakase/"*

    install -Dm644 share/applications/rawmakase.desktop \
      "$out/share/applications/rawmakase.desktop"
    install -Dm644 share/icons/hicolor/scalable/apps/rawmakase.svg \
      "$out/share/icons/hicolor/scalable/apps/rawmakase.svg"
    install -Dm644 share/thumbnailers/rawmakase.thumbnailer \
      "$out/share/thumbnailers/rawmakase.thumbnailer"

    if [ -d share/licenses/rawmakase ]; then
      install -dm755 "$out/share/licenses/rawmakase"
      cp -a --no-preserve=ownership share/licenses/rawmakase/. \
        "$out/share/licenses/rawmakase/"
    fi

    makeWrapper "$out/lib/rawmakase/rawmakase" "$out/bin/rawmakase" \
      --suffix PATH : "${
        lib.makeBinPath [
          dbus
          xdg-utils
        ]
      }"

    runHook postInstall
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    desktop-file-utils
    patchelf
    python3
  ];

  installCheckPhase = ''
    runHook preInstallCheck

    desktop-file-validate "$out/share/applications/rawmakase.desktop"
    ${lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
      HOME="$TMPDIR" "$out/bin/rawmakase" --version | grep -Fq "${finalAttrs.version}"
    ''}

    runHook postInstallCheck
  '';

  meta = {
    description = "Fast, Lightroom-compatible RAW photo editor";
    homepage = "https://github.com/pch/rawmakase";
    changelog = "https://github.com/pch/rawmakase/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "rawmakase";
  };
})
