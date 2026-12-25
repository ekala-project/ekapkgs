{
  lib,
  stdenv,
  fetchFromGitHub,
  callPackage,
  qt6,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "omacalc";
  version = "0.2.2";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "omacalc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-I+WxkMz/2hCf4OpJKu99+30c0CxyxFD0M6eSLFDLs1I=";
  };

  nativeBuildInputs = [
    qt6.qmake
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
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

  # v0.2.2 ships no desktop assets. The launcher, icon and their MIT notice
  # come from omacom/omarchy-pkgs@b73a15f4ece33e0508034c8570146a4a56cd481d.
  installPhase = ''
    install -Dm755 omacalc "$out/bin/omacalc"
    install -Dm644 ${./omacalc.desktop} "$out/share/applications/omacalc.desktop"
    install -Dm644 ${./omacalc.svg} "$out/share/icons/hicolor/scalable/apps/omacalc.svg"
    install -Dm644 LICENSE fonts/OFL.txt -t "$out/share/licenses/omacalc"
    install -Dm644 ${./LICENSE.assets} "$out/share/licenses/omacalc/LICENSE.assets"
  '';

  passthru.tests.smoke = callPackage ./smoke-test.nix { omacalc = finalAttrs.finalPackage; };

  meta = {
    description = "Simple keyboard-driven calculator for Omarchy";
    homepage = "https://github.com/omacom/omacalc";
    license = with lib.licenses; [
      mit
      ofl
    ];
    platforms = lib.platforms.linux;
    mainProgram = "omacalc";
  };
})
