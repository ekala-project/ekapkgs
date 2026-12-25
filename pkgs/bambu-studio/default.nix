{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  appimageTools,
  autoPatchelfHook,
  cacert,
  cairo,
  curl,
  dbus,
  fontconfig,
  gdk-pixbuf,
  glib,
  glib-networking,
  gstreamer,
  gtk3,
  libdrm,
  libGL,
  libsecret,
  libx11,
  openssl,
  pango,
  systemdLibs,
  wayland,
  webkitgtk_4_1,
  runCommand,
  desktop-file-utils,
}:

let
  caBundle = "${cacert}/etc/ssl/certs/ca-bundle.crt";
in
stdenvNoCC.mkDerivation (
  finalAttrs:
  let
    release = builtins.head (lib.splitString "-" finalAttrs.version);
  in
  {
    pname = "bambu-studio";
    version = "02.09.02.65-20261208142859";

    src = fetchurl {
      url = "https://github.com/bambulab/BambuStudio/releases/download/v${release}/BambuStudio_ubuntu24.04-v${finalAttrs.version}.AppImage";
      hash = "sha256-epT+1ehRFX3W7BiHenZX3W1kByhMWSc20xRFVe1bwEw=";
    };

    dontUnpack = true;

    dontStrip = true;

    dontWrapGApps = true;

    nativeBuildInputs = [
      autoPatchelfHook
      gtk3.wrapGAppsHook
    ];

    buildInputs = [
      stdenv.cc.cc.lib
      cairo
      dbus
      fontconfig
      gdk-pixbuf
      glib
      glib-networking
      gstreamer
      gstreamer.plugins-base
      gstreamer.plugins-good
      gstreamer.plugins-bad
      gtk3
      libdrm
      libGL
      libx11
      pango
      wayland
      webkitgtk_4_1
    ];

    installPhase =
      let
        image = appimageTools.extract {
          inherit (finalAttrs) pname version src;
        };
      in
      ''
        runHook preInstall

        # The slicer locates printer profiles, shaders and web views relative to its executable.
        mkdir -p "$out/lib/bambu-studio" "$out/bin"
        cp -r ${image}/{bin,resources} "$out/lib/bambu-studio/"
        addAutoPatchelfSearchPath "$out/lib/bambu-studio/bin"

        desktop="$out/share/applications/BambuStudio.desktop"
        install -Dm644 ${image}/BambuStudio.desktop "$desktop"
        substituteInPlace "$desktop" \
          --replace-fail 'Exec=AppRun' 'Exec=bambu-studio' \
          --replace-fail 'Name=BambuStudio' 'Name=Bambu Studio'
        cp -r ${image}/usr/share/icons "$out/share/"

        runHook postInstall
      '';

    # Keep AppRun's locale workaround and let the optional networking plugin find its libraries.
    preFixup = ''
      makeWrapper "$out/lib/bambu-studio/bin/bambu-studio" "$out/bin/bambu-studio" \
        "''${gappsWrapperArgs[@]}" \
        --set LC_ALL C \
        --prefix LD_LIBRARY_PATH : ${
          lib.makeLibraryPath [
            curl
            libsecret
            openssl
            systemdLibs
          ]
        } \
        --set-default SSL_CERT_FILE ${caBundle} \
        --set-default CURL_CA_BUNDLE ${caBundle} \
        --set-default WEBKIT_DISABLE_COMPOSITING_MODE 1 \
        --set-default WEBKIT_DISABLE_DMABUF_RENDERER 1
    '';

    passthru.ekapkgs-update.update-script = toString ./list-versions.sh;

    passthru.tests.smoke =
      runCommand "bambu-studio-smoke"
        {
          nativeBuildInputs = [ desktop-file-utils ];
        }
        ''
          export HOME="$TMPDIR"
          pkg=${finalAttrs.finalPackage}
          desktop-file-validate "$pkg/share/applications/BambuStudio.desktop"
          test -s "$pkg/share/icons/hicolor/128x128/apps/BambuStudio.png"
          test -s "$pkg/lib/bambu-studio/resources/profiles/BBL.json"
          "$pkg/bin/bambu-studio" --help > help
          grep -Fx "BambuStudio-${release}:" help
          touch "$out"
        '';

    meta = {
      description = "3D model slicer for Bambu Lab printers (official binary)";
      homepage = "https://github.com/bambulab/BambuStudio";
      changelog = "https://github.com/bambulab/BambuStudio/releases/tag/v${release}";
      # The application can download and load a proprietary networking plugin.
      license = with lib.licenses; [
        agpl3Plus
        unfree
      ];
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      platforms = [ "x86_64-linux" ];
      mainProgram = "bambu-studio";
    };
  }
)
