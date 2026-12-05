{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  libsodium,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "minisign";
  version = "2.0.0";

  src = fetchFromGitHub {
    repo = "minisign";
    owner = "jedisct1";
    tag = finalAttrs.version;
    sha256 = "sha256-+prpTA2S62NZZiLhy2q48uV99Lr1i/Q1Gl0Yz+urwG0=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
  ];

  buildInputs = [ libsodium ];

  meta = {
    description = "Simple tool for signing files and verifying signatures";
    homepage = "https://jedisct1.github.io/minisign/";
    license = lib.licenses.isc;
    platforms = lib.platforms.unix;
    mainProgram = "minisign";
  };
})
