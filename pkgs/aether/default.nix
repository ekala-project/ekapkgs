# Wails v2 application: a Go backend with an embedded Svelte/Vite frontend.
# main.go embeds frontend/dist, so the frontend is built first and copied in
# before `go build`. This mirrors `wails build` without the wails CLI.
{
  lib,
  buildGoModule,
  buildNpmPackage,
  fetchFromGitHub,
  callPackage,
  coreutils,
  pkg-config,
  gtk3,
  webkitgtk,
  glib,
}:

buildGoModule (finalAttrs: {
  pname = "aether";
  version = "4.33.0";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "aether";
    tag = "v${finalAttrs.version}";
    hash = "sha256-L72Zlxjer5b52+QCIoE5GSRadBEeBFFXw4estcHDZaQ=";
  };

  vendorHash = "sha256-i8Tr4zKm+LaaZ/zKA8yoZC5mv2s4DUqaeT7Iq0uB+ME=";

  frontend = buildNpmPackage {
    pname = "aether-frontend";
    inherit (finalAttrs) version src;

    sourceRoot = "${finalAttrs.src.name}/frontend";

    npmDepsHash = "sha256-pKMbskfU6w1PO9eQvffoBk8HMmvrpkLZ3l6p6Y/czgU=";

    # The lockfile omits the optional @emnapi/* peers of the wasm32 fallback
    # bindings, which `npm ci` otherwise rejects as out of sync.
    npmFlags = [ "--legacy-peer-deps" ];

    installPhase = ''
      cp -r dist "$out"
    '';
  };

  postPatch = ''
    rm -rf frontend/dist
    cp -r ${finalAttrs.frontend} frontend/dist
  '';

  nativeBuildInputs = [
    pkg-config
    gtk3.wrapGAppsHook
  ];

  buildInputs = [
    webkitgtk.gtk3
    gtk3
    glib
  ];

  # `production` selects the real Wails runtime instead of a stub, and
  # `webkit2_41` links against WebKitGTK 4.1.
  tags = [
    "production"
    "webkit2_41"
  ];

  # Use the upstream package-manager guard for both the GUI and the CLI.
  ldflags = [
    "-X aether/cli.Version=${finalAttrs.version}"
    "-X aether/internal/update.packageUpdateCommand=Nix"
  ];

  # The tests' fake omarchy scripts call coreutils from /bin, absent in the sandbox.
  preCheck = ''
    for tool in ln mkdir rm; do
      substituteInPlace internal/omarchy/native_test.go internal/theme/writer_test.go \
        --replace-quiet "/bin/$tool " "${coreutils}/bin/$tool "
    done
  '';

  postInstall = ''
    install -Dm644 LICENSE "$out/share/licenses/aether/LICENSE"
    install -Dm644 build/linux/aether.desktop "$out/share/applications/aether.desktop"
    install -Dm644 li.oever.aether.url-handler.desktop -t "$out/share/applications"
    install -Dm644 assets/aether-icon-512.png "$out/share/icons/hicolor/512x512/apps/aether.png"
  '';

  passthru.tests.smoke = callPackage ./smoke-test.nix { aether = finalAttrs.finalPackage; };

  meta = {
    description = "Generate Omarchy themes from wallpaper colors";
    homepage = "https://github.com/omacom/aether";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "aether";
  };
})
