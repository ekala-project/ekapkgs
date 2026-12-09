{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  tzdata,
  replaceVars,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "howard-hinnant-date";
  version = "3.0.6";

  src = fetchFromGitHub {
    owner = "HowardHinnant";
    repo = "date";
    tag = "v${finalAttrs.version}";
    hash = "sha256-eQmoY+12f5+GP3dHcpxR4HnAF0/HFJUDEM3vKynmW9I=";
  };

  patches = [
    # Without this patch, this library will drop a `tzdata` directory into
    # `~/Downloads` if it cannot find `/usr/share/zoneinfo`. Make the path it
    # searches for `zoneinfo` be the one from the `tzdata` package.
    (replaceVars ./make-zoneinfo-available.diff {
      inherit tzdata;
    })
  ];

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  cmakeEntries = {
    BUILD_TZ_LIB = true;
    BUILD_SHARED_LIBS = true;
    USE_SYSTEM_TZ_DB = true;
  };

  outputs = [
    "out"
    "dev"
  ];

  # fixes "cycle detected in build"
  postInstall = lib.optionalString stdenv.hostPlatform.isWindows ''
    mkdir $dev/lib
    mv $out/CMake $dev/lib/cmake
  '';

  meta = {
    license = lib.licenses.mit;
    description = "Date and time library based on the C++11/14/17 <chrono> header";
    homepage = "https://github.com/HowardHinnant/date";
    platforms = with lib.platforms; unix ++ windows;
  };
})
