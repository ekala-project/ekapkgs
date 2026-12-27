{
  lib,
  gcc15Stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  aquamarine,
  cairo,
  pango,
  libGL,
  hyprgraphics,
  libgbm,
  wayland,
  hyprlang,
  hyprtoolkit,
  hyprutils,
  libdrm,
  pixman,
  libxkbcommon,
}:

gcc15Stdenv.mkDerivation (finalAttrs: {
  pname = "hyprland-guiutils";
  version = "0.2.2";

  src = fetchFromGitHub {
    owner = "hyprwm";
    repo = "hyprland-guiutils";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Ee78BRFi+MrmgHmmW+2dZUEI1R3cssEzza0ar3fsNX8=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
  ];

  buildInputs = [
    aquamarine
    cairo
    pango
    libGL
    hyprgraphics
    libgbm
    wayland
    hyprlang
    hyprtoolkit
    hyprutils
    libdrm
    pixman
    libxkbcommon
  ];

  strictDeps = true;

  meta = {
    description = "Dialogs, welcome screens and run prompt for Hyprland";
    mainProgram = "hyprland-dialog";
    homepage = "https://github.com/hyprwm/hyprland-guiutils";
    changelog = "https://github.com/hyprwm/hyprland-guiutils/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
  };
})
