{
  lib,
  llvm,
  fetchFromGitHub,
  cmake,
  ninja,
  pkg-config,
  openssl,
  nghttp2,
  nlohmann_json,
  simdjson,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

# The vendored jaal library needs C++26 structured binding packs (P1061),
# which require GCC 16+ or clang 22+; upstream builds releases with clang 22
llvm.v22.pkgs.stdenv.mkDerivation (finalAttrs: {
  pname = "agentty";
  version = "0.9.73";

  src = fetchFromGitHub {
    # upstream moved and renamed the project to xibe; the old repo is a stub
    owner = "xibe-ai";
    repo = "xibe";
    tag = "v${finalAttrs.version}";
    hash = "sha256-i3K0inGhga0Rwhda0Ose/ffShhXGb6f3lWkW5RLLK2Y=";
    fetchSubmodules = true;
  };

  nativeBuildInputs = [
    cmake.configurePhaseHook
    cmake
    ninja
    pkg-config
  ];

  buildInputs = [
    openssl
    nghttp2
    nlohmann_json
    simdjson
  ];

  cmakeEntries = {
    FETCHCONTENT_TRY_FIND_PACKAGE_MODE = "ALWAYS";
    AGENTTY_USE_MIMALLOC = false;
    MAYA_NATIVE_TUNING = false;
  };

  installPhase = ''
    runHook preInstall
    install -Dm755 agentty $out/bin/agentty
    runHook postInstall
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
    writableTmpDirAsHomeHook
  ];

  meta = {
    description = "Terminal-native AI coding agent";
    homepage = "https://github.com/xibe-ai/xibe";
    changelog = "https://github.com/1ay1/agentty/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.fromSource ];
    mainProgram = "agentty";
    platforms = lib.platforms.unix;
  };
})
