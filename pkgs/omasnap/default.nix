{
  lib,
  stdenv,
  fetchFromGitHub,
  callPackage,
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
  version = "1.26.2";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "omasnap";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4mNe+ZOaBV/nrSd9Wos+eBR+vb/1HQOrD5J2mlJ2uck=";
  };

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "/usr/share/wayland-protocols" "${wayland-protocols}/share/wayland-protocols"
  '';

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

  cmakeBuildType = "Release";

  cmakeEntries = {
    OMASNAP_VERSION = finalAttrs.version;
  };

  # The running Hyprland session supplies its matching hyprctl.
  qtWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    "${lib.makeBinPath [
      wl-clipboard
      tesseract
    ]}"
  ];

  postInstall = ''
    install -Dm644 "$src/README.md" "$out/share/doc/omasnap/README.md"
    install -Dm644 "$src/LICENSE" "$out/share/licenses/omasnap/LICENSE"
  '';

  passthru.tests.smoke = callPackage ./smoke-test.nix { omasnap = finalAttrs.finalPackage; };

  meta = {
    description = "Capture and annotate screenshots on Hyprland";
    homepage = "https://github.com/omacom/omasnap";
    license = with lib.licenses; [
      mit
      ofl
      isc
    ];
    platforms = lib.platforms.linux;
    mainProgram = "omasnap";
  };
})
