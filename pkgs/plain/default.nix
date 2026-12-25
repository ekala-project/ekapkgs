{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  qt6,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "plain";
  version = "0.4.3";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "plain";
    tag = "v${finalAttrs.version}";
    hash = "sha256-o8H6K9kQIVI3QVHid1UZyE5xoilGyGiS4LTkhxt0Rog=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtwayland
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 plain "$out/bin/plain"
    install -Dm644 "$src/LICENSE" "$out/share/licenses/plain/LICENSE"
    install -Dm644 "$src/pkgbuild/plain.svg" "$out/share/icons/hicolor/scalable/apps/plain.svg"
    install -Dm644 "$src/pkgbuild/plain.desktop" "$out/share/applications/plain.desktop"
    install -Dm644 "$src/README.md" "$out/share/doc/plain/README.md"
    runHook postInstall
  '';

  meta = {
    description = "Omarchy's text editor for config files";
    homepage = "https://github.com/omacom/plain";
    license = lib.licenses.mit;
    mainProgram = "plain";
    platforms = lib.platforms.linux;
  };
})
