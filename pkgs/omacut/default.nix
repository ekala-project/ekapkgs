{
  lib,
  stdenv,
  fetchFromGitHub,
  callPackage,
  qt6,
  ffmpeg,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "omacut";
  version = "0.4.0";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "omacut";
    tag = "v${finalAttrs.version}";
    hash = "sha256-g6xtaj6XSkP4B49H6McLQXV2pK9y0i2MwSF8R341mxw=";
  };

  nativeBuildInputs = [
    qt6.qmake
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtmultimedia
    qt6.qtsvg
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

  qtWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    "${lib.makeBinPath [ ffmpeg ]}"
  ];

  installPhase = ''
    install -Dm755 omacut "$out/bin/omacut"
    install -Dm644 LICENSE "$out/share/licenses/omacut/LICENSE"
    install -Dm644 pkgbuild/omacut.svg "$out/share/icons/hicolor/scalable/apps/omacut.svg"
    install -Dm644 pkgbuild/omacut.desktop "$out/share/applications/omacut.desktop"
  '';

  passthru.tests.smoke = callPackage ./smoke-test.nix { omacut = finalAttrs.finalPackage; };

  meta = {
    description = "Trim and export video clips";
    homepage = "https://github.com/omacom/omacut";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "omacut";
  };
})
