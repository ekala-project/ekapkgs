{
  lib,
  gcc16Stdenv,
  fetchFromGitHub,
  pkg-config,
  cmake,
  cairo,
  hyprutils,
  hyprwayland-scanner,
  libGL,
  libjpeg,
  libxkbcommon,
  pango,
  wayland,
  wayland-protocols,
  wayland-scanner,
  libxdmcp,
}:
gcc16Stdenv.mkDerivation (finalAttrs: {
  pname = "hyprpicker";
  version = "0.4.8";

  src = fetchFromGitHub {
    owner = "hyprwm";
    repo = "hyprpicker";
    tag = "v${finalAttrs.version}";
    hash = "sha256-oFZ7DUtYYVsrK2Wb5BG2Dg7cn/MfXAfdMNStHEML23Q=";
  };

  cmakeBuildType = "Release";

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    hyprwayland-scanner
    pkg-config
  ];

  buildInputs = [
    cairo
    hyprutils
    hyprwayland-scanner
    libGL
    libjpeg
    libxkbcommon
    pango
    wayland
    wayland-protocols
    wayland-scanner
    libxdmcp
  ];

  postInstall = ''
    mkdir -p $out/share/licenses
    install -Dm644 $src/LICENSE -t $out/share/licenses/hyprpicker
  '';

  meta = {
    description = "Wlroots-compatible Wayland color picker that does not suck";
    homepage = "https://github.com/hyprwm/hyprpicker";
    changelog = "https://github.com/hyprwm/hyprpicker/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
    mainProgram = "hyprpicker";
  };
})
