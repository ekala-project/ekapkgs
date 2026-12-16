{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  makeDesktopItem,
  nodejs,
  electron_44,
  element-web,
  callPackage,
  typescript,
  node-gyp,
  python3,
  tsx,
  sqlcipher,
  # command line arguments which are always set
  commandLineArgs ? "",
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm,
  faketty,
  asar,
  copyDesktopItems,
}:

let
  electron = electron_44;
  seshat = callPackage ./seshat { };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "element-desktop";
  version = "1.12.30";

  src = fetchFromGitHub {
    owner = "element-hq";
    repo = "element-web";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4MdfIEfpWtYHmBGMX7d1S/PgUpHLTLIkVT28/LpeSm0=";
  };

  pnpmDeps = fetchPnpmDeps {
    pname = "element";
    inherit (finalAttrs)
      version
      src
      ;
    inherit pnpm;
    fetcherVersion = 3;
    hash = lib.fakeHash;
  };

  # the monorepo also carries module tags (e.g. module/banner/v2.2.0) and rc prereleases
  passthru.ekapkgs-update.version-regex = "^v([0-9]+\\.[0-9]+\\.[0-9]+)$";

  env.ELECTRON_SKIP_BINARY_DOWNLOAD = "1";

  nativeBuildInputs = [
    asar
    copyDesktopItems
    nodejs
    makeWrapper
    typescript
    pnpm
    pnpmConfigHook
    tsx
    faketty
    node-gyp
    python3
  ];

  inherit seshat;

  postPatch = ''
    cd apps/desktop

    cp -r ${electron.dist} electron-dist
    chmod -R u+w electron-dist

    # `@electron/fuses` tries to run `codesign` and fails. Disable and use autoSignDarwinBinariesHook instead
    substituteInPlace ./electron-builder.ts \
      --replace-fail "resetAdHocDarwinSignature:" "// resetAdHocDarwinSignature:"

    # Need to disable asar integrity check to copy in native seshat files, see postBuild phase
    substituteInPlace ./electron-builder.ts \
      --replace-fail "enableEmbeddedAsarIntegrityValidation: true" "enableEmbeddedAsarIntegrityValidation: false"

    cd ../../
  '';

  # faketty is required to work around a bug in nx.
  # See: https://github.com/nrwl/nx/issues/22445
  buildPhase = ''
    runHook preBuild

    # to prevent node-gyp from trying to download electron-headers
    export npm_config_nodedir="${electron.headers}"

    export VERSION=${finalAttrs.version}

    # Not used here because we link element-web in installPhase, but electron-builder throws an error if it is not present
    asar p ${element-web} apps/desktop/webapp.asar

    faketty pnpm -C apps/desktop exec nx build:ts
    faketty pnpm -C apps/desktop exec nx build:res
    pnpm -C apps/desktop exec electron-builder --dir -c.electronDist=electron-dist -c.electronVersion=${electron.version} -c.mac.identity=null

    cd apps/desktop

    # relative path to app.asar differs on Linux and MacOS
    packed=$(find ./dist -name app.asar)
    asar extract "$packed" tmp-app

    # linking here leads to Error: tmp-app/node_modules/matrix-seshat: file ... links out of the package
    cp -r $seshat tmp-app/node_modules/matrix-seshat

    asar pack tmp-app "$packed"

    # element-web is linked into the output during installPhase.
    find ./dist -name webapp.asar -delete

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin" "$out/share"

    cp -a dist/*-unpacked/resources $out/share/element

    ln -s '${element-web}' "$out/share/element/webapp"

    # icon, used in makeDesktopItem
    mkdir -p "$out/share/icons/hicolor/512x512/apps"
    ln -s "$out/share/element/build/icon.png" "$out/share/icons/hicolor/512x512/apps/element.png"

    # executable wrapper
    makeWrapper '${lib.getExe electron}' "$out/bin/element-desktop" \
      --add-flags "$out/share/element/app.asar" \
      --set LD_PRELOAD ${sqlcipher}/lib/libsqlcipher.so \
      --add-flags "''${NIXOS_OZONE_WL:+''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --add-flags ${lib.escapeShellArg commandLineArgs}

    runHook postInstall
  '';

  # The desktop item properties should be kept in sync with data from upstream:
  # https://github.com/element-hq/element-web/blob/develop/apps/desktop/package.json
  desktopItems = [
    (makeDesktopItem {
      name = "element-desktop";
      exec = "element-desktop %u";
      icon = "element";
      desktopName = "Element";
      genericName = "Matrix Client";
      comment = finalAttrs.meta.description;
      categories = [
        "Network"
        "InstantMessaging"
        "Chat"
      ];
      startupWMClass = "Element";
      mimeTypes = [
        "x-scheme-handler/element"
        "x-scheme-handler/io.element.desktop"
      ];
    })
  ];

  meta = {
    description = "Matrix client for desktop";
    homepage = "https://element.io/";
    changelog = "https://github.com/element-hq/element-web/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.agpl3Plus;
    inherit (electron.meta) platforms;
    mainProgram = "element-desktop";
  };
})
