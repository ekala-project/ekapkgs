{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  copyDesktopItems,
  makeDesktopItem,
  alsa-lib,
  curl,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  openblas,
  vulkan-loader,
  wayland,
}:

let
  system = stdenv.hostPlatform.system;

  fileIds = {
    x86_64-linux = "c954afdfa9cc596fe56c4b8cd4f7c48a72544ff62c453c1ab85669a2d8a5889e";
    aarch64-linux = "9fafffd0b1da47dcc01deed822cfe00ee8a965f15560e1e282091ac8fbdb6ff1";
  };

  hashes = {
    x86_64-linux = "sha256-yVSv36nMWW/lbEuM1PfEinJUT/YsRTwauFZpotiliJ4=";
    aarch64-linux = "sha256-n6//0LHaR9zAHe7YIs/gDuipZfFVYOHiggkayPvbb/E=";
  };

  fileId = fileIds.${system} or (throw "hex-bin: unsupported system ${system}");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "hex-bin";
  version = "3.9.1";

  src = fetchurl {
    name = "hex-${finalAttrs.version}-${system}";
    url = "https://anoma.ly/release/hex/files/${fileId}/hex";
    hash = hashes.${system};
  };

  dontUnpack = true;

  dontConfigure = true;

  dontBuild = true;

  dontStrip = true;

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
  ];

  buildInputs = [
    alsa-lib
    curl
    libxkbcommon
    stdenv.cc.cc.lib
    vulkan-loader
  ];

  runtimeDependencies = [
    libx11
    libxcb
    libxcursor
    libxi
    openblas
    wayland
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "hex";
      desktopName = "Hex";
      comment = "Local voice dictation";
      exec = "hex";
      icon = "audio-input-microphone";
      categories = [
        "Utility"
        "Accessibility"
      ];
      startupNotify = true;
    })
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 "$src" "$out/bin/hex"

    install -dm755 "$out/lib/systemd/user"
    cat > "$out/lib/systemd/user/hex.service" <<EOF
    [Unit]
    Description=Hex background dictation
    PartOf=graphical-session.target
    After=graphical-session.target
    StartLimitIntervalSec=60
    StartLimitBurst=5

    [Service]
    Type=notify
    NotifyAccess=main
    ExecStart=$out/bin/hex service
    EnvironmentFile=-%h/.local/share/hex/session.env
    Restart=on-failure
    RestartSec=3
    TimeoutStopSec=30
    UMask=0077

    [Install]
    WantedBy=graphical-session.target
    EOF

    runHook postInstall
  '';

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "Voice dictation app by Anomaly: hold a key, speak, and it types";
    homepage = "https://github.com/anomalyco/hex";
    changelog = "https://github.com/anomalyco/hex/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "hex";
  };
})
