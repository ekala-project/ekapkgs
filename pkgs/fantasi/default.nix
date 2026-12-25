{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  qt6,
  ffmpeg,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fantasi";
  version = "0.3.4";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "fantasi";
    tag = "v${finalAttrs.version}";
    hash = "sha256-iF5Or+Ug8D0sEVa8H39ebgMyuMN5J8t6Apnhw0A1Gnk=";
  };

  env.LC_ALL = "C.UTF-8";

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
    qt6.qtshadertools
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtmultimedia
    qt6.qtsvg
    qt6.qtwayland
  ];

  # Generate previews and waveforms even outside an Omarchy session.
  qtWrapperArgs = [ "--prefix PATH : ${lib.makeBinPath [ ffmpeg ]}" ];

  meta = {
    description = "Make and change images with Omarchy local image models";
    homepage = "https://github.com/omacom/fantasi";
    license = lib.licenses.mit;
    mainProgram = "fantasi";
    platforms = lib.platforms.linux;
  };
})
