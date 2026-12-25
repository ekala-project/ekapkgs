{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  qt6,
  ffmpeg,
  zlib,
  libwebp,
  source-highlight,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "hype";
  version = "0.7.1";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "hype";
    tag = "v${finalAttrs.version}";
    hash = "sha256-LeON8trdFa2xlLkSnBDXkuXs2pL9wKzh/FQFay47+Rw=";
  };

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'set(HYPE_VERSION dev)' 'set(HYPE_VERSION "${finalAttrs.version}")'
  '';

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
    qt6.qtimageformats
    qt6.qtsvg
    qt6.qtwayland
    zlib
    libwebp
  ];

  qtWrapperArgs = [
    "--prefix PATH : ${
      lib.makeBinPath [
        ffmpeg
        source-highlight
      ]
    }"
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 hype "$out/bin/hype"
    install -Dm644 "$src/LICENSE" "$out/share/licenses/hype/LICENSE"
    install -Dm644 "$src/pkgbuild/hype.svg" "$out/share/icons/hicolor/scalable/apps/hype.svg"
    install -Dm644 "$src/pkgbuild/hype.desktop" "$out/share/applications/hype.desktop"
    install -Dm644 "$src/README.md" "$out/share/doc/hype/README.md"
    runHook postInstall
  '';

  meta = {
    description = "Markdown presentations with a visual slide editor";
    homepage = "https://github.com/omacom/hype";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "hype";
  };
})
