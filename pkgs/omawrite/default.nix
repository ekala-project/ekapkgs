{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  qt6,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "omawrite";
  version = "0.7.9";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "omawrite";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7v2t5Wc4z/brg0KfgyE4t/qMykAI0QmlljMHe3+FXtA=";
  };

  env.LC_ALL = "C.UTF-8";

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtsvg
    qt6.qtwayland
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 omawrite "$out/bin/omawrite"
    install -Dm644 "$src/pkgbuild/omawrite.desktop" "$out/share/applications/omawrite.desktop"
    install -Dm644 "$src/pkgbuild/omawrite.svg" "$out/share/icons/hicolor/scalable/apps/omawrite.svg"
    install -Dm644 "$src/LICENSE" "$src/fonts/OFL.txt" -t "$out/share/licenses/omawrite"
    runHook postInstall
  '';

  meta = {
    description = "Markdown writing app for Omarchy";
    homepage = "https://github.com/omacom/omawrite";
    license = [
      lib.licenses.mit
      lib.licenses.ofl
    ];
    mainProgram = "omawrite";
    platforms = lib.platforms.linux;
  };
})
