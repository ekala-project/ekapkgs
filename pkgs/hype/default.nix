{
  lib,
  stdenv,
  fetchFromGitHub,
  callPackage,
  qt6,
  ffmpeg,
  zlib,
  libwebp,
  source-highlight,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "hype";
  version = "0.4.3";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "hype";
    tag = "v${finalAttrs.version}";
    hash = "sha256-GOhNOPuOf4eXcXUZfylJYccUW7vsifAahqOIBzytZ48=";
  };

  nativeBuildInputs = [
    qt6.qmake
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtmultimedia
    qt6.qtimageformats
    qt6.qtsvg
    zlib
    libwebp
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

  # Video conversion and code highlighting call these tools by name.
  qtWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    "${lib.makeBinPath [
      ffmpeg
      source-highlight
    ]}"
  ];

  installPhase = ''
    install -Dm755 hype "$out/bin/hype"
    install -Dm644 LICENSE "$out/share/licenses/hype/LICENSE"
    install -Dm644 pkgbuild/hype.svg "$out/share/icons/hicolor/scalable/apps/hype.svg"
    install -Dm644 pkgbuild/hype.desktop "$out/share/applications/hype.desktop"
  '';

  passthru.tests.smoke = callPackage ./smoke-test.nix { hype = finalAttrs.finalPackage; };

  meta = {
    description = "Markdown presentations with a visual slide editor";
    homepage = "https://github.com/omacom/hype";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "hype";
  };
})
