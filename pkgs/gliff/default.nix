# Hyprland remote desktop: GUI client, SSH-launched server and diagnostics.
# The server is invoked per connection, not as a resident service.
{
  lib,
  rustPlatform,
  fetchFromGitHub,
  callPackage,
  pkg-config,
  nasm,
  patchelf,
  gtk4,
  libadwaita,
  dbus,
  libdrm,
  libgbm,
  libva,
  libxkbcommon,
  wayland,
  vulkan-loader,
  openssh,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "gliff";
  version = "0.5.0";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "gliff";
    tag = "v${finalAttrs.version}";
    hash = "sha256-SknRXyh6rdg/EeeCskuAHd+qBNBq7efp0DGnC+E6zQM=";
  };

  cargoHash = "sha256-+XC4GEpWbwzkJUThWEBHarAFimFae+zZLM3A9AO2SVM=";

  nativeBuildInputs = [
    pkg-config
    nasm
    patchelf
    gtk4.wrapGAppsHook
  ];

  buildInputs = [
    gtk4
    libadwaita
    dbus
    libdrm
    libgbm
    libva
    libxkbcommon
    wayland
  ];

  # Omarchy's remote-session probe uses `pgrep -x gliff-server`. Wrapping the
  # server would rename its ELF to .gliff-server-wrapped and hide it from
  # that probe, so only the GTK client gets the application wrapper.
  dontWrapGApps = true;

  # ash loads Vulkan dynamically, and the client spawns ssh by name.
  # The GTK wrapper also supplies schemas and the icon-theme search path.
  preFixup = ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ vulkan-loader ]}
      --prefix PATH : ${lib.makeBinPath [ openssh ]}
    )
  '';

  postInstall = ''
    install -Dm644 pkgbuild/gliff.desktop "$out/share/applications/gliff.desktop"
    install -Dm644 pkgbuild/gliff.svg "$out/share/icons/hicolor/scalable/apps/gliff.svg"
    install -Dm644 LICENSE NOTICE -t "$out/share/licenses/gliff"
    install -Dm644 README.md docs/hardware-quirks.md -t "$out/share/doc/gliff"
  '';

  postFixup = ''
    wrapGApp "$out/bin/gliff"
    for program in gliff-server gliff-probe; do
      patchelf --add-rpath ${lib.makeLibraryPath [ vulkan-loader ]} "$out/bin/$program"
    done
  '';

  passthru.tests.smoke = callPackage ./smoke-test.nix { gliff = finalAttrs.finalPackage; };

  meta = {
    description = "Hyprland remote desktop over SSH with GPU or CPU H.264 video";
    homepage = "https://github.com/omacom/gliff";
    license = with lib.licenses; [
      mit
      bsd2
    ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "gliff";
  };
})
