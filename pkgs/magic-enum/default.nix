{
  fetchFromGitHub,
  lib,
  stdenv,
  cmake,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "magic-enum";
  version = "0.10.0";

  src = fetchFromGitHub {
    owner = "Neargye";
    repo = "magic_enum";
    tag = "v${finalAttrs.version}";
    hash = "sha256-z4SqLGczKtSIEnppPgl1uIoZbt/brmZ4dNIXDt09F0g=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  cmakeEntries = {
    CMAKE_INSTALL_INCLUDEDIR = "include";
    CMAKE_INSTALL_LIBDIR = "lib";
  };

  meta = {
    description = "Static reflection for enums (to string, from string, iteration) for modern C++";
    homepage = "https://github.com/Neargye/magic_enum";
    changelog = "https://github.com/Neargye/magic_enum/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
})
