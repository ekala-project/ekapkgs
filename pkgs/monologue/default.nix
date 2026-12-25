{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  qt6,
  ffmpeg,
  libjpeg_turbo,
  libpulseaudio,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "monologue";
  version = "0.4.1";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "monologue";
    tag = "v${finalAttrs.version}";
    hash = "sha256-YksthuX2lXMYiYofvrlPElbiBB5p7g4eEEby8q13WLo=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtmultimedia
    qt6.qtsvg
    qt6.qtwayland
    libjpeg_turbo
    libpulseaudio
  ];

  qtWrapperArgs = [
    "--prefix PATH : ${lib.makeBinPath [ ffmpeg ]}"
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 monologue "$out/bin/monologue"
    install -Dm644 "$src/LICENSE" "$out/share/licenses/monologue/LICENSE"
    install -Dm644 "$src/pkgbuild/monologue.svg" \
      "$out/share/icons/hicolor/scalable/apps/monologue.svg"
    install -Dm644 "$src/pkgbuild/monologue.desktop" \
      "$out/share/applications/monologue.desktop"
    runHook postInstall
  '';

  meta = {
    description = "Record and trim webcam video";
    homepage = "https://github.com/omacom/monologue";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "monologue";
  };
})
