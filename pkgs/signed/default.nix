{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  qt6,
  poppler-qt6,
  qpdf,
  nss,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "signed";
  version = "0.3.2";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "signed";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gTaHcPbmHrXbg8qWuWrSgprEyy34imRrQUFPK4uBh0A=";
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
    qt6.qtwayland
    poppler-qt6
    qpdf
    nss
  ];

  # The certificate dialog invokes certutil and pk12util.
  qtWrapperArgs = [ "--prefix PATH : ${lib.makeBinPath [ nss.tools ]}" ];

  installPhase = ''
    runHook preInstall
    install -Dm755 signed "$out/bin/signed"
    install -Dm644 "$src/pkgbuild/signed.svg" "$out/share/icons/hicolor/scalable/apps/signed.svg"
    install -Dm644 "$src/pkgbuild/signed.desktop" "$out/share/applications/signed.desktop"
    install -Dm644 "$src/LICENSE" "$out/share/licenses/signed/LICENSE"
    install -Dm644 "$src/README.md" "$out/share/doc/signed/README.md"
    runHook postInstall
  '';

  meta = {
    description = "Sign PDFs and fill them in with text and dates";
    homepage = "https://github.com/omacom/signed";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "signed";
  };
})
