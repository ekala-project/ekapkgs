{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "trompeloeil";
  version = "50";

  src = fetchFromGitHub {
    owner = "rollbear";
    repo = "trompeloeil";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-Dsx62vzt87pB3AfGiNC1X55wcyo9ruajRaA2J25P4Qs=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  meta = {
    description = "Header only C++14 mocking framework";
    homepage = "https://github.com/rollbear/trompeloeil";
    license = lib.licenses.boost;
    platforms = lib.platforms.unix;
  };
})
