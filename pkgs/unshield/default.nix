{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  zlib,
  openssl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "unshield";
  version = "1.8.0";

  src = fetchFromGitHub {
    owner = "twogood";
    repo = "unshield";
    tag = finalAttrs.version;
    sha256 = "sha256-L+nqrW8j4J/P3guVGcA8VcAGoSZiGCdSYyjR4Gr2DZ4=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  buildInputs = [
    zlib
    openssl
  ];

  meta = {
    description = "Tool and library to extract CAB files from InstallShield installers";
    homepage = "https://github.com/twogood/unshield";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "unshield";
  };
})
