{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "charls";
  version = "2.4.7";

  src = fetchFromGitHub {
    owner = "team-charls";
    repo = "charls";
    tag = finalAttrs.version;
    hash = "sha256-nGlLryE8bcg6MGEwDiVOne9q8dUHGSF0XOr1gbcQN6E=";
  };

  postPatch = ''
    substituteInPlace src/charls-template.pc  \
      --replace '$'{prefix}/@CMAKE_INSTALL_LIBDIR@ @CMAKE_INSTALL_FULL_LIBDIR@  \
      --replace '$'{prefix}/@CMAKE_INSTALL_INCLUDEDIR@ @CMAKE_INSTALL_FULL_INCLUDEDIR@
  '';

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  cmakeEntries = {
    BUILD_SHARED_LIBS = true;
  };

  doCheck = true;

  meta = {
    homepage = "https://github.com/team-charls/charls";
    description = "JPEG-LS library implementation in C++";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
  };
})
