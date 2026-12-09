{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libspecbleach";
  version = "0.4.1";

  src = fetchFromGitHub {
    owner = "lucianodato";
    repo = "libspecbleach";
    tag = "v${finalAttrs.version}";
    hash = "sha256-rZdlrsTeVNZ6hzUBe57fWx4NqQYL/MdVUiYmQUDeoJQ=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  cmakeEntries = {
    ENABLE_EXAMPLES = false;
    ENABLE_TESTS = false;
  };

  passthru.tests.pkg-config = testers.pkg-config.hasModules {
    package = finalAttrs.finalPackage;
  };

  meta = {
    description = "C library for audio noise reduction";
    homepage = "https://github.com/lucianodato/libspecbleach";
    changelog = "https://github.com/lucianodato/libspecbleach/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.lgpl2;
    pkgConfigModules = [ "specbleach" ];
    platforms = lib.platforms.unix;
  };
})
