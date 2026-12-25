{
  lib,
  stdenv,
  fetchFromGitHub,
  callPackage,
  cmake,
  pkg-config,
  qt6,
  ffmpeg,
  bash,
  makeFontsConf,
  dejavu_fonts,
  dbus,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "flowtunes";
  version = "0.4.1";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "flowtunes";
    tag = "v${finalAttrs.version}";
    hash = "sha256-x9Hv7vNwqJFEcdngw72Snf2qmYp34nyi7HDvhCB7VPs=";
  };

  postPatch = ''
    substituteInPlace tests/flowtunes_tests.cpp \
      --replace-fail '/bin/bash' '${bash}/bin/bash' \
      --replace-fail '/bin/sh' '${bash}/bin/sh'
  '';

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
    qt6.qtshadertools
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtmultimedia
    qt6.qtsvg
    qt6.qtwayland
  ];

  env.LC_ALL = "C.UTF-8";

  # Generate previews and waveforms even outside an Omarchy session.
  qtWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    "${lib.makeBinPath [ ffmpeg ]}"
  ];

  nativeCheckInputs = [ ffmpeg ];

  checkPhase = ''
    export HOME="$TMPDIR/home" QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software
    export QML_IMPORT_PATH="${qt6.qtdeclarative}/${qt6.qtbase.qtQmlPrefix}:${qt6.qtmultimedia}/${qt6.qtbase.qtQmlPrefix}"
    export QT_PLUGIN_PATH="${qt6.qtsvg}/${qt6.qtbase.qtPluginPrefix}:${qt6.qtmultimedia}/${qt6.qtbase.qtPluginPrefix}"
    export FONTCONFIG_FILE=${makeFontsConf { fontDirectories = [ dejavu_fonts ]; }}
    mkdir -p "$HOME"
    ${dbus}/bin/dbus-run-session --config-file=${dbus}/share/dbus-1/session.conf -- ./flowtunes_tests
  '';

  passthru.tests = {
    withChecks = finalAttrs.finalPackage.overrideAttrs { doCheck = true; };
    smoke = callPackage ./smoke-test.nix { flowtunes = finalAttrs.finalPackage; };
  };

  meta = {
    description = "Endless music in the genre you pick, made with Omarchy local music models";
    homepage = "https://github.com/omacom/flowtunes";
    license = lib.licenses.mit;
    mainProgram = "flowtunes";
    platforms = lib.platforms.linux;
  };
})
