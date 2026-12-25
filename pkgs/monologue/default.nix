{
  lib,
  stdenv,
  fetchFromGitHub,
  callPackage,
  pkg-config,
  qt6,
  ffmpeg,
  libpulseaudio,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "monologue";
  version = "0.3.0";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "monologue";
    tag = "v${finalAttrs.version}";
    hash = "sha256-juzlFfzZ9ZtCKwy8/ckJAOhgN+4NwZ3QyN4Fzr8Vvqs=";
  };

  # QIcon takes a Qt resource path; a qrc URL is treated as a local file name.
  postPatch = ''
    substituteInPlace src/main.cpp \
      --replace-fail 'QIcon("qrc:/monologue.svg")' 'QIcon(":/monologue.svg")'
  '';

  nativeBuildInputs = [
    qt6.qmake
    qt6.wrapQtAppsHook
    pkg-config # common.pri: PKGCONFIG += libpulse
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtmultimedia
    qt6.qtsvg
    libpulseaudio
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
    install -Dm755 monologue "$out/bin/monologue"
    install -Dm644 LICENSE "$out/share/licenses/monologue/LICENSE"
    install -Dm644 pkgbuild/monologue.svg "$out/share/icons/hicolor/scalable/apps/monologue.svg"
    install -Dm644 pkgbuild/monologue.desktop "$out/share/applications/monologue.desktop"
  '';

  passthru.tests.smoke = callPackage ./smoke-test.nix { monologue = finalAttrs.finalPackage; };

  meta = {
    description = "Record and trim webcam video";
    homepage = "https://github.com/omacom/monologue";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "monologue";
  };
})
