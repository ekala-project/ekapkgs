{
  lib,
  stdenv,
  fetchFromGitHub,
  callPackage,
  pkg-config,
  qt6,
  poppler,
  qpdf,
  nss,
}:

let
  # Signed renders pages through poppler-qt6, which the shared poppler
  # build leaves disabled. Build the bindings against the same Qt.
  poppler-qt6 = (poppler.override { suffix = "qt6"; }).overrideAttrs (old: {
    buildInputs = old.buildInputs ++ [ qt6.qtbase ];

    cmakeEntries = old.cmakeEntries // {
      ENABLE_QT6 = true;
    };

    dontWrapQtApps = true;
  });
in
stdenv.mkDerivation (finalAttrs: {
  pname = "signed";
  version = "0.3.1";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "signed";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fH5jXdO0uNsRblramzU0lcP3Dvv7pMZjf41FdE3lKjY=";
  };

  nativeBuildInputs = [
    qt6.qmake
    qt6.wrapQtAppsHook
    pkg-config
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtwayland
    poppler-qt6
    qpdf
    nss
  ];

  # The qtbase setup hook only adds native inputs to QMAKEPATH under
  # strictDeps, so qmake cannot see the Qt modules from buildInputs.
  preConfigure = ''
    for dep in ${toString finalAttrs.buildInputs}; do
      if [ -d "$dep/mkspecs" ]; then
        QMAKEPATH="''${QMAKEPATH:+$QMAKEPATH:}$dep"
      fi
    done
  '';

  # The certificate dialog invokes certutil and pk12util.
  qtWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    "${lib.makeBinPath [ nss.tools ]}"
  ];

  installPhase = ''
    install -Dm755 signed "$out/bin/signed"
    install -Dm644 pkgbuild/signed.svg "$out/share/icons/hicolor/scalable/apps/signed.svg"
    install -Dm644 pkgbuild/signed.desktop "$out/share/applications/signed.desktop"
    install -Dm644 LICENSE -t "$out/share/licenses/signed"
  '';

  passthru = {
    inherit poppler-qt6;
    tests.smoke = callPackage ./smoke-test.nix { signed = finalAttrs.finalPackage; };
  };

  meta = {
    description = "Sign PDFs and fill them in with text and dates";
    homepage = "https://github.com/omacom/signed";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "signed";
  };
})
