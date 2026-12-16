{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  libpng,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "zint";
  version = "2.16.0";

  outputs = [
    "out"
    "lib"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "zint";
    repo = "zint";
    tag = finalAttrs.version;
    hash = "sha256-5zVGtnm6QdehDL+R7ZNq7AdgUIOIySPWGlS6GbJK+/4=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    ninja
  ];

  propagatedBuildInputs = [
    libpng
    zlib
  ];

  cmakeEntries = {
    ZINT_QT6 = false;
    ZINT_FRONTEND = true;
  };

  meta = {
    description = "Barcode generating tool and library";
    homepage = "https://www.zint.org.uk";
    changelog = "https://github.com/zint/zint/blob/${finalAttrs.src.rev}/ChangeLog";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.all;
    mainProgram = "zint";
  };
})
