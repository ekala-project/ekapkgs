{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  desktop-file-utils,
  makeBinaryWrapper,
  fontconfig,
  freetype,
  libGL,
  libxcb,
  libxkbcommon,
  openssl,
  vulkan-loader,
  wayland,
  gitMinimal,
  glib,
  util-linux,
  xdg-utils,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "disktree";
  version = "1.6.0";

  src = fetchFromGitHub {
    owner = "tobi";
    repo = "disktree";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9osklBZOayBxaYuL/P5H8VMi9e63385Hihn8QoIl3Kg=";
  };

  cargoHash = "sha256-USfXoQcZsUXRULoyNIk3UAsjeDTmLUdr5u3HU8Ng8Y0=";

  nativeBuildInputs = [
    pkg-config
    desktop-file-utils
    makeBinaryWrapper
  ];

  buildInputs = [
    fontconfig
    freetype
    libGL
    libxcb
    libxkbcommon
    openssl
    vulkan-loader
    wayland
  ];

  nativeCheckInputs = [
    glib
    util-linux # findmnt, used by the generated delete scripts
  ];

  # disktree-core's tests call rustix::process::geteuid, but the crate only
  # enables rustix's "fs" feature; a workspace-wide build gets "process" via
  # feature unification, testing the crate on its own does not.
  postPatch = ''
    substituteInPlace crates/disktree-core/Cargo.toml \
      --replace-fail 'rustix = { version = "1.1", features = ["fs"] }' \
                     'rustix = { version = "1.1", features = ["fs", "process"] }'
  '';

  cargoBuildFlags = [ "--package=disktree-app" ];
  cargoTestFlags = [ "--package=disktree-core" ];

  postInstall = ''
    install -Dm644 assets/disktree.svg \
      "$out/share/icons/hicolor/scalable/apps/disktree.svg"
    install -d "$out/share/applications"
    substitute packaging/disktree.desktop.in \
      "$out/share/applications/disktree.desktop" \
      --replace-fail '@BINDIR@' "$out/bin" \
      --replace-fail '@VERSION@' '${finalAttrs.version}'
    desktop-file-validate "$out/share/applications/disktree.desktop"
  '';

  postFixup = ''
    # GPUI loads the display and graphics libraries dynamically.
    patchelf "$out/bin/disktree" --add-rpath ${
      lib.makeLibraryPath [
        libGL
        vulkan-loader
        wayland
      ]
    }
    wrapProgram "$out/bin/disktree" \
      --prefix PATH : ${
        lib.makeBinPath [
          gitMinimal
          glib
          xdg-utils
        ]
      }
  '';

  passthru.ekapkgs-update.version-regex = "^v([0-9]+\\.[0-9]+\\.[0-9]+)$";

  meta = {
    description = "Disk usage treemap for finding and removing files";
    homepage = "https://github.com/tobi/disktree";
    changelog = "https://github.com/tobi/disktree/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "disktree";
    platforms = lib.platforms.linux;
  };
})
