{
  lib,
  stdenv,
  fetchFromGitHub,
  callPackage,
  qt6,
  makeFontsConf,
  dejavu_fonts,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "omawrite";
  version = "0.6.0";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "omawrite";
    tag = "v${finalAttrs.version}";
    hash = "sha256-4AQHwEB4mswqOYSYnA8PihsYQSU/oRl62HgdQ0rFPwM=";
  };

  # Qt 6.12's Material dialog measures the footer against its own width.
  # Let the shortcut list determine the width until upstream's new dialog.
  postPatch = ''
    substituteInPlace src/Main.qml --replace-fail 'id: shortcutsDialog' \
      'id: shortcutsDialog
        implicitWidth: implicitContentWidth + leftPadding + rightPadding'
  '';

  nativeBuildInputs = [
    qt6.qmake
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtsvg
    qt6.qtwayland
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

  env.LC_ALL = "C.UTF-8";

  checkPhase = ''
    export HOME="$TMPDIR/home" QT_QPA_PLATFORM=offscreen
    export QML_IMPORT_PATH="${qt6.qtdeclarative}/${qt6.qtbase.qtQmlPrefix}"
    export FONTCONFIG_FILE=${makeFontsConf { fontDirectories = [ dejavu_fonts ]; }}
    mkdir -p "$HOME"
    (cd tests && qmake tests.pro && make -j"$NIX_BUILD_CORES" && ./tst_omawrite)
  '';

  installPhase = ''
    install -Dm755 omawrite "$out/bin/omawrite"
    install -Dm644 pkgbuild/omawrite.desktop -t "$out/share/applications"
    install -Dm644 pkgbuild/omawrite.svg -t "$out/share/icons/hicolor/scalable/apps"
    install -Dm644 LICENSE fonts/OFL.txt -t "$out/share/licenses/omawrite"
  '';

  passthru.tests = {
    withChecks = finalAttrs.finalPackage.overrideAttrs { doCheck = true; };
    smoke = callPackage ./smoke-test.nix { omawrite = finalAttrs.finalPackage; };
  };

  meta = {
    description = "Markdown writing app for Omarchy";
    homepage = "https://github.com/omacom/omawrite";
    license = with lib.licenses; [
      mit
      ofl
    ];
    mainProgram = "omawrite";
    platforms = lib.platforms.linux;
  };
})
