{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  boost,
  cereal,
  immer,
  zug,
  catch2,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "lager";
  version = "0.1.3";

  src = fetchFromGitHub {
    owner = "arximboldi";
    repo = "lager";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xJxLLvOQxti0s1Lr1EWqYiuJLoHkSOUHiz5COnE5aog=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  buildInputs = [
    boost
    cereal
    immer
    zug
  ];

  checkInputs = [
    catch2
  ];

  cmakeEntries = {
    lager_BUILD_DEBUGGER_EXAMPLES = false;
    lager_BUILD_DOCS = false;
    lager_BUILD_EXAMPLES = false;
    lager_BUILD_TESTS = finalAttrs.finalPackage.doCheck;
  };

  # Fix a typo that keeps the QML tests from being skipped without Qt
  postPatch = ''
    substituteInPlace test/CMakeLists.txt \
      --replace-fail 'set(''${out_required} TRUE' 'set(''${out_qt_required} TRUE'
  '';

  # remove BUILD file to avoid conflicts with the build directory
  preConfigure = ''
    rm BUILD
  '';

  doCheck = true;

  dontWrapQtApps = true;

  meta = {
    changelog = "https://github.com/arximboldi/lager/releases/tag/${finalAttrs.src.tag}";
    description = "C++ library for value-oriented design using the unidirectional data-flow architecture -- Redux for C++";
    homepage = "https://sinusoid.es/lager/";
    license = lib.licenses.mit;
  };
})
