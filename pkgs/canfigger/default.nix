{
  lib,
  stdenv,
  fetchFromGitHub,
  meson,
  ninja,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "canfigger";
  version = "0.3.3";

  src = fetchFromGitHub {
    owner = "andy5995";
    repo = "canfigger";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xiZlbRUBugrOds0+LvTeVBx86zylorBB7LT8SPyS1Wg=";
  };

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    ninja
  ];

  meta = {
    description = "Lightweight library designed to parse configuration files";
    homepage = "https://github.com/andy5995/canfigger";
    changelog = "https://github.com/andy5995/canfigger/blob/${finalAttrs.src.rev}/ChangeLog.txt";
    license = lib.licenses.mit;
    mainProgram = "canfigger";
    platforms = lib.platforms.all;
  };
})
