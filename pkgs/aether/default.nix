{
  lib,
  stdenvNoCC,
  buildGoModule,
  fetchFromGitHub,
  fetchNpmDeps,
  nodejs,
  pkg-config,
  webkitgtk,
  gtk3,
  glib,
}:

buildGoModule (finalAttrs: {
  pname = "aether";
  version = "5.1.0";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "aether";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qUvH3NOFWjc0VUjU2q6ZBVtGxGKkJ+MSBmbrVU6UfJs=";
  };

  vendorHash = "sha256-i8Tr4zKm+LaaZ/zKA8yoZC5mv2s4DUqaeT7Iq0uB+ME=";

  nativeBuildInputs = [
    pkg-config
    gtk3.wrapGAppsHook
  ];

  buildInputs = [
    webkitgtk.gtk3
    gtk3
    glib
  ];

  # Wails v2 production desktop build: `production` selects the real app
  # runtime, and `webkit2_41` links against WebKitGTK 4.1.
  tags = [
    "production"
    "webkit2_41"
  ];

  # Use the upstream package-manager guard for both the GUI and the CLI.
  ldflags = [
    "-X aether/cli.Version=${finalAttrs.version}"
    "-X aether/internal/update.packageUpdateCommand=Nix"
  ];

  postPatch = ''
    substituteInPlace internal/update/managed.go \
      --replace-fail 'aether is managed by your package manager. To update it, run: %s' \
        'Aether is managed by %s. Update your profile or system configuration.'
  '';

  preBuild = ''
    rm -rf frontend/dist
    cp -r ${finalAttrs.passthru.frontend} frontend/dist
  '';

  # GUI app — tests require a running desktop/display environment.
  doCheck = false;

  postInstall = ''
    install -Dm644 LICENSE "$out/share/licenses/aether/LICENSE"
    install -Dm644 build/linux/aether.desktop "$out/share/applications/aether.desktop"
    install -Dm644 li.oever.aether.url-handler.desktop \
      "$out/share/applications/li.oever.aether.url-handler.desktop"
    install -Dm644 icon.png "$out/share/pixmaps/aether.png"
    install -Dm644 assets/aether-icon-512.png \
      "$out/share/icons/hicolor/512x512/apps/aether.png"
  '';

  passthru = {
    npmDeps = fetchNpmDeps {
      name = "aether-${finalAttrs.version}-npm-deps";
      inherit (finalAttrs) src;
      sourceRoot = "${finalAttrs.src.name}/frontend";
      hash = "sha256-pKMbskfU6w1PO9eQvffoBk8HMmvrpkLZ3l6p6Y/czgU=";
    };

    # Svelte/Vite frontend -> frontend/dist (consumed via //go:embed).
    frontend = stdenvNoCC.mkDerivation {
      pname = "aether-frontend";
      inherit (finalAttrs) version src;
      sourceRoot = "${finalAttrs.src.name}/frontend";

      nativeBuildInputs = [ nodejs ];

      dontConfigure = true;

      buildPhase = ''
        runHook preBuild
        export npm_config_cache="$PWD/npm-cache"
        cp -r "${finalAttrs.passthru.npmDeps}"/. "$npm_config_cache"/
        chmod -R u+w "$npm_config_cache"
        npm install --offline --no-audit --no-fund --no-progress
        patchShebangs node_modules
        npm run build
        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall
        mkdir "$out"
        cp -r dist/. "$out"/
        runHook postInstall
      '';
    };
  };

  meta = {
    description = "Desktop theming — extract colors from wallpapers and apply cohesive themes";
    homepage = "https://github.com/omacom/aether";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "aether";
  };
})
