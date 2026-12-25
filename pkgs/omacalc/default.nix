{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  qt6,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "omacalc";
  version = "0.4.2";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "omacalc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-7VnysQdDX9I/a1hQZjcZlvLy9ioxeC4UDls/FSYIQtw=";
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
    install -Dm755 omacalc "$out/bin/omacalc"
    install -Dm644 "$src/pkgbuild/omacalc.desktop" "$out/share/applications/omacalc.desktop"
    install -Dm644 "$src/pkgbuild/omacalc.svg" "$out/share/icons/hicolor/scalable/apps/omacalc.svg"
    install -Dm644 "$src/LICENSE" "$src/fonts/OFL.txt" -t "$out/share/licenses/omacalc"
    runHook postInstall
  '';

  meta = {
    description = "Simple calculator built with Qt Quick";
    homepage = "https://github.com/omacom/omacalc";
    license = [
      lib.licenses.mit
      lib.licenses.ofl
    ];
    platforms = lib.platforms.linux;
    mainProgram = "omacalc";
  };
})
