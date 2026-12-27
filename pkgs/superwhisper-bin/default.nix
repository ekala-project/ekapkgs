{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  gobject-introspection,
  zstd,
  python3,
  at-spi2-core,
  cairo,
  coreutils,
  fcitx5,
  fontconfig,
  gdk-pixbuf,
  glib,
  graphene,
  gtk4,
  gtk4-layer-shell,
  jq,
  procps,
  vulkan-loader,
  libxcb,
  libxkbcommon,
  bash,
}:

let
  desktopPython = python3.withPackages (ps: [
    ps.pygobject3
    ps.pycairo
  ]);

  platformMap = {
    x86_64-linux = "x86_64";
    aarch64-linux = "aarch64";
  };

  system = stdenv.hostPlatform.system;
  arch = platformMap.${system} or (throw "superwhisper-bin: unsupported system ${system}");

  hashes = {
    x86_64-linux = "sha256-CoOj3n1InH7tss7gwiy47rweKf23LUI3Cv642nEK+/4=";
    aarch64-linux = "sha256-CQ67nDoe/0jrL1/RZXy4uNUyRp5P7W0RDyZG0/sGMUc=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "superwhisper-bin";
  version = "1.5.1";

  src = fetchurl {
    url = "https://tux.superwhisper.com/${arch}/v${finalAttrs.version}/superwhisper-omarchy-${arch}-${finalAttrs.version}.tar.zst";
    hash = hashes.${system};
  };

  nativeBuildInputs = [
    autoPatchelfHook
    gobject-introspection
    gtk4.wrapGAppsHook
    zstd
    desktopPython
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    at-spi2-core
    cairo
    fcitx5
    fontconfig
    gdk-pixbuf
    glib
    graphene
    gtk4
    vulkan-loader
    libxcb
    libxkbcommon
  ];

  dontConfigure = true;

  dontBuild = true;

  dontStrip = true;

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix PATH : ${lib.makeBinPath [ desktopPython ]}
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ gtk4-layer-shell ]}
    )
  '';

  unpackPhase = ''
    runHook preUnpack
    tar --zstd -xf "$src"
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    bundle="superwhisper-omarchy-${arch}-${finalAttrs.version}"
    install -dm755 "$out/opt/superwhisper" "$out/bin"
    cp -a --no-preserve=ownership "$bundle/app/." "$out/opt/superwhisper/"
    rm -f "$out/opt/superwhisper/scripts/omarchy-menu-rows.py"

    sed -i '1s|^#!/usr/bin/env bash|#!${bash}/bin/bash|' "$out/opt/superwhisper/run.sh"

    cat > "$out/bin/superwhisper" <<EOF
    #!${bash}/bin/bash
    export SUPERWHISPER_HYPR_BINDINGS="\''${XDG_CONFIG_HOME:-\$HOME/.config}/superwhisper/hypr-block.lua"
    mkdir -p "\''${SUPERWHISPER_HYPR_BINDINGS%/*}"
    if [[ ! -e \$SUPERWHISPER_HYPR_BINDINGS ]]; then
      install -m600 /dev/null "\$SUPERWHISPER_HYPR_BINDINGS"
    fi
    if [[ \''${1:-} == "update" ]]; then
      echo "Superwhisper is managed by Nix; update the package instead." >&2
      exit 1
    fi
    exec "$out/opt/superwhisper/run.sh" "\$@"
    EOF
    chmod 0755 "$out/bin/superwhisper"

    install -dm755 "$out/lib/systemd/user"
    cat > "$out/lib/systemd/user/superwhisper.service" <<EOF
    [Unit]
    Description=Superwhisper dictation
    After=graphical-session.target pipewire.service
    PartOf=graphical-session.target

    [Service]
    Type=simple
    ExecStart=$out/bin/superwhisper daemon
    ExecStopPost=$out/bin/superwhisper playback-restore
    Restart=on-failure
    RestartSec=2
    KillMode=control-group
    TimeoutStopSec=15
    UMask=0077

    [Install]
    WantedBy=graphical-session.target
    EOF

    install -dm755 "$out/share/applications"
    cat > "$out/share/applications/superwhisper.desktop" <<'EOF'
    [Desktop Entry]
    Type=Application
    Name=Superwhisper
    Comment=Local and cloud voice dictation
    Exec=foot --app-id=com.superwhisper.settings --title=Superwhisper --font="JetBrainsMono Nerd Font,Superwhisper TUI:size=12" env SW_TUI_LOGO=font superwhisper settings
    Icon=superwhisper
    Terminal=false
    Categories=Utility;Accessibility;
    EOF

    cat > "$out/share/applications/superwhisper-url.desktop" <<'EOF'
    [Desktop Entry]
    Type=Application
    Name=Superwhisper License Activation
    Exec=superwhisper open-url %u
    Icon=superwhisper
    Terminal=false
    NoDisplay=true
    MimeType=x-scheme-handler/superwhisper;
    EOF

    if [ -f "$bundle/app/assets/linux-status/SuperwhisperTUI.ttf" ]; then
      install -Dm644 "$bundle/app/assets/linux-status/SuperwhisperTUI.ttf" \
        "$out/share/fonts/truetype/SuperwhisperTUI.ttf"
    fi
    for size in 16 32 64 128 256 512 1024; do
      if [ -f "$bundle/app/assets/app-icon/$size.png" ]; then
        install -Dm644 "$bundle/app/assets/app-icon/$size.png" \
          "$out/share/icons/hicolor/''${size}x''${size}/apps/superwhisper.png"
      fi
    done
    if [ -f "$bundle/app/assets/fcitx5/superwhisper.conf.in" ]; then
      install -dm755 "$out/share/fcitx5/addon"
      sed "s|@LIBRARY@|$out/opt/superwhisper/lib/fcitx5/libsuperwhisper-fcitx5|" \
        "$bundle/app/assets/fcitx5/superwhisper.conf.in" \
        > "$out/share/fcitx5/addon/superwhisper.conf"
    fi

    runHook postInstall
  '';

  doInstallCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  nativeInstallCheckInputs = [ jq ];

  installCheckPhase = ''
    runHook preInstallCheck
    mkdir -m 700 "$TMPDIR/home" "$TMPDIR/runtime"
    env -i PYTHONDONTWRITEBYTECODE=1 HOME="$TMPDIR/home" XDG_RUNTIME_DIR="$TMPDIR/runtime" \
      XDG_CURRENT_DESKTOP=Hyprland PATH=${
        lib.makeBinPath [
          coreutils
          procps
        ]
      } \
      "$out/bin/superwhisper" doctor --json > doctor.json || test "$?" = 1
    jq -e '
      .checks | INDEX(.name) |
      .["desktop Python bindings"].status == "ok" and
      .["SVG image loader"].status == "ok" and
      .["layer shell"].status == "ok"
    ' doctor.json || { cat doctor.json >&2; exit 1; }
    runHook postInstallCheck
  '';

  passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

  meta = {
    description = "Local and cloud voice dictation";
    homepage = "https://superwhisper.com";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames hashes;
    mainProgram = "superwhisper";
  };
})
