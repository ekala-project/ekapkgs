{
  lib,
  fetchurl,
  runCommand,
  buildFHSEnv,
  ostree,
  cacert,
  gnupg,
  jq,
}:

let
  version = "2.0.91.121";
  base = "https://international.download.nvidia.com/GFNLinux/flatpak";
  rev = "2d6980eccd345013b51cd833f377f02f5f86e8408639fd0c50db33c96989d913";

  repoFile = fetchurl {
    url = "${base}/geforcenow.flatpakrepo";
    hash = "sha256-sc6Th5MxoVAoEke1I55/irBKRpKaeGN/lSjVg1B3nbw=";
  };

  src =
    runCommand "geforcenow-${version}-source"
      {
        nativeBuildInputs = [
          ostree
          gnupg
        ];
        outputHashMode = "recursive";
        outputHashAlgo = "sha256";
        outputHash = "sha256-gXvOiFEZDPA5V+8qZyz1Euw6Xj4NeXwEC1l+e1aqO+w=";
      }
      ''
        export HOME="$TMPDIR"
        export SSL_CERT_FILE="${cacert}/etc/ssl/certs/ca-bundle.crt"
        ostree --repo=repo init --mode=bare-user-only
        ostree --repo=repo remote add --set=tls-ca-path="$SSL_CERT_FILE" nvidia ${base}/geforcenow_repo
        sed -n 's/^GPGKey=//p' ${repoFile} | base64 -d | ostree --repo=repo remote gpg-import --stdin nvidia
        ostree --repo=repo pull --disable-static-deltas nvidia ${rev}
        ostree --repo=repo checkout -U ${rev} checkout
        cp -a checkout/files "$out"
      '';

  client = runCommand "geforcenow-${version}-client" { nativeBuildInputs = [ jq ]; } ''
    mkdir -p "$out"
    cp -r ${src}/{cef,mall,nvc,nvtelemetry,share} "$out/"
    test -x "$out/cef/GeForceNOW"
    test -x "$out/cef/GeForceNOWContainer"
    jq -e '.build.version == "${version}" and .selfUpdate.pluginEnabled == false' \
      "$out/mall/shared/assets/config/config.json" >/dev/null
    substituteInPlace "$out/cef/Resources/GeForceNOW.json" \
      --replace-fail '"nv-startup-autoupdate=true"' '"nv-startup-autoupdate=false"'
  '';

  libraryPath = root: "${root}/cef:${root}/cef/dependencies:${root}/nvc:${root}/nvc/gfn";
in
buildFHSEnv {
  pname = "geforcenow";
  inherit version;
  executableName = "GeForceNOW";

  targetPkgs =
    p: with p; [
      alsa-lib
      at-spi2-core
      cairo
      cups
      dbus
      expat
      fontconfig
      freetype
      gdk-pixbuf
      glib
      gtk3
      iproute2
      libdrm
      libgbm
      libglvnd
      libpulseaudio
      libsecret
      libva
      libx11
      libxcb
      libxcomposite
      libxcursor
      libxdamage
      libxext
      libxfixes
      libxi
      libxkbcommon
      libxrandr
      libxrender
      libxscrnsaver
      libxtst
      libxxf86vm
      lsb-release
      nspr
      nss
      pango
      pciutils
      pipewire
      procps
      systemd
      util-linux
      vulkan-loader
      wayland
      xdg-utils
      xrandr
      zlib
    ];

  extraBuildCommands = ''
    lib="$out/usr/lib64"
    find ${client} -type f \( -name GeForceNOW -o -name GeForceNOWContainer -o -name '*.so*' \) -print0 |
      while IFS= read -r -d "" binary; do
        "$lib/ld-linux-x86-64.so.2" --inhibit-cache \
          --library-path "${libraryPath client}:$lib" --list "$binary" >/dev/null
      done
  '';

  extraPreBwrapCmds = ''
    ignored+=(/run)
    runLinks=()
    for path in /run/*; do
      [[ $path == /run/host ]] || runLinks+=(--symlink "/host$path" "$path")
    done
  '';

  extraBwrapArgs = [
    "--ro-bind ${client} /app"
    ''--ro-bind ${client} "$HOME/.var/NVIDIA/GeForceNOW"''
    "--bind /run /host/run"
    ''"''${runLinks[@]}"''
    "--symlink /etc /run/host/etc"
    "--symlink /etc/os-release /run/host/os-release"
  ];

  profile = ''
    export LD_LIBRARY_PATH="${libraryPath "/app"}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    mkdir -p "''${XDG_STATE_HOME:-$HOME/.local/state}/NVIDIA/GeForceNOW/logs/NvContainer"
    cd /app/cef || exit 1
  '';

  runScript = "/app/cef/GeForceNOW";

  extraInstallCommands = ''
    cp -r ${client}/share "$out/"
    substituteInPlace "$out/share/applications/com.nvidia.geforcenow.desktop" \
      --replace-fail 'Exec=GeForceNOW' $'Exec=GeForceNOW\nStartupWMClass=GeForceNOW' \
      --replace-fail 'Categories=Network;Game;' 'Categories=Game;'
  '';

  meta = {
    description = "NVIDIA GeForce NOW cloud gaming client";
    homepage = "https://www.nvidia.com/en-us/geforce-now/";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "GeForceNOW";
  };
}
