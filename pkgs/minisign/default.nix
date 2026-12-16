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
  version = "2.0.1";

  src = fetchFromGitHub {
    repo = "minisign";
    owner = "jedisct1";
    tag = finalAttrs.version;
    sha256 = "sha256-0QenZ45LXv8Y1Bct9tTgAblsFHpohS8855Y7Ose45lU=";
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
