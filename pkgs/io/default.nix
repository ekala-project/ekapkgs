{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "io";
  version = "2026.04.20-native-final";

  src = fetchFromGitHub {
    owner = "IoLanguage";
    repo = "io";
    tag = finalAttrs.version;
    fetchSubmodules = true;
    hash = "sha256-YqIIqshB5yoWSINr+H/BTKF/F3scqxK0NJOvoC9m77A=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  preConfigure = ''
    # Bind Libs STATIC to avoid a segfault when relinking
    sed -i 's/basekit SHARED/basekit STATIC/' libs/basekit/CMakeLists.txt
    sed -i 's/garbagecollector SHARED/garbagecollector STATIC/' libs/garbagecollector/CMakeLists.txt
  '';

  # Error paths return IONIL from functions returning non-object pointers
  env.NIX_CFLAGS_COMPILE = "-Wno-error=incompatible-pointer-types";

  installCheckPhase = ''
    $out/bin/io
    $out/bin/io_static
  '';

  # Releases after 2026.04.20-native-final are WebAssembly-only builds (no
  # CMake/native target); only follow the native line
  passthru.ekapkgs-update.version-regex = "^([0-9.]+-native[a-z-]*)$";

  meta = {
    description = "Io programming language";
    homepage = "https://iolanguage.org/";
    license = lib.licenses.bsd3;
    platforms = [ "x86_64-linux" ];
  };
})
