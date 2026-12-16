{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  expat,
  pkg-config,
  systemdLibs,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sdbus-cpp";
  version = "1.6.0";

  src = fetchFromGitHub {
    owner = "kistler-group";
    repo = "sdbus-cpp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-h4eSVBm5VO5ol883dFKoilVGAcQVANNbFFVxKib2D48=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
  ];

  buildInputs = [
    expat
    systemdLibs
  ];

  cmakeFlags = [
    (lib.cmakeBool (
      if lib.versionOlder finalAttrs.version "2.0.0" then "BUILD_CODE_GEN" else "SDBUSCPP_BUILD_CODEGEN"
    ) true)
  ];

  # sdbus-cpp is the 1.x API line; 2.x is packaged separately as sdbus-cpp_2
  passthru.ekapkgs-update.semver-strategy = "minor";

  meta = {
    homepage = "https://github.com/Kistler-Group/sdbus-cpp";
    changelog = "https://github.com/Kistler-Group/sdbus-cpp/blob/v${finalAttrs.version}/ChangeLog";
    description = "High-level C++ D-Bus library designed to provide easy-to-use yet powerful API";
    license = lib.licenses.lgpl2Only;
    mainProgram = "sdbus-c++-xml2cpp";
    platforms = lib.platforms.linux;
  };
})
