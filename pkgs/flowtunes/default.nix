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
  pname = "flowtunes";
  version = "0.4.1";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "flowtunes";
    tag = "v${finalAttrs.version}";
    hash = "sha256-x9Hv7vNwqJFEcdngw72Snf2qmYp34nyi7HDvhCB7VPs=";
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
    description = "Endless music in the genre you pick, made with Omarchy local music models";
    homepage = "https://github.com/omacom/flowtunes";
    license = lib.licenses.mit;
    mainProgram = "flowtunes";
    platforms = lib.platforms.linux;
  };
})
