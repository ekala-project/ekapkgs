{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  pkg-config,
  qt6,
  kdePackages,
  wayland,
  wayland-scanner,
  wayland-protocols,
  libdeflate,
  wl-clipboard,
  tesseract,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "omasnap";
  version = "1.27.0";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "omasnap";
    tag = "v${finalAttrs.version}";
    hash = "sha256-filquoTe+UG0OrttEuFKhk8AxXJWe11Ju9olR57BYnA=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    ninja
    pkg-config
    wayland-scanner
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    kdePackages.layer-shell-qt
    wayland
    wayland-protocols
    libdeflate
  ];

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "/usr/share/wayland-protocols" "${wayland-protocols}/share/wayland-protocols"
  '';

  cmakeBuildType = "Release";

  cmakeEntries = {
    OMASNAP_VERSION = finalAttrs.version;
  };

  # The running Hyprland session supplies its matching hyprctl.
  qtWrapperArgs = [
    "--prefix PATH : ${
      lib.makeBinPath [
        wl-clipboard
        tesseract
      ]
    }"
  ];

  postInstall = ''
    install -Dm644 "$src/README.md" "$out/share/doc/omasnap/README.md"
    install -Dm644 "$src/LICENSE" "$out/share/licenses/omasnap/LICENSE"
  '';

  meta = {
    description = "Capture and annotate screenshots on Hyprland";
    homepage = "https://github.com/omacom/omasnap";
    license = [
      lib.licenses.mit
      lib.licenses.ofl
      lib.licenses.isc
    ];
    platforms = lib.platforms.linux;
    mainProgram = "omasnap";
  };
})
