{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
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
  version = "0.5.1";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "gliff";
    tag = "v${finalAttrs.version}";
    hash = "sha256-j4BW8qNqBx39H4c1uqcYHs/OuGeC1laMuEXWFtc8UBA=";
  };

  cargoHash = "sha256-9QdsqnSy9dttYUhASP8UaD2RB4U8BBFCBD1q4nNB/Lk=";

  nativeBuildInputs = [
    pkg-config
    patchelf
    gtk4.wrapGAppsHook
  ]
  ++ lib.optionals stdenv.hostPlatform.isx86_64 [ nasm ];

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

  # Omarchy's remote-session probe uses pgrep -x gliff-server. Wrapping the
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
    install -Dm644 LICENSE "$out/share/licenses/gliff/LICENSE"
    install -Dm644 NOTICE "$out/share/licenses/gliff/NOTICE"
    install -Dm644 README.md "$out/share/doc/gliff/README.md"
    install -Dm644 docs/hardware-quirks.md "$out/share/doc/gliff/hardware-quirks.md"
  '';

  postFixup = ''
    wrapGApp "$out/bin/gliff"
    for program in gliff-server gliff-probe; do
      patchelf --add-rpath ${lib.makeLibraryPath [ vulkan-loader ]} "$out/bin/$program"
    done
  '';

  meta = {
    description = "Hyprland remote desktop over SSH with GPU or CPU H.264 video";
    homepage = "https://github.com/omacom/gliff";
    license = [
      lib.licenses.mit
      lib.licenses.bsd2
    ];
    platforms = lib.platforms.linux;
    mainProgram = "gliff";
  };
})
