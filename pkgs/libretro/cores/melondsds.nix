{
  lib,
  fetchFromGitHub,
  fmt,
  glm,
  howard-hinnant-date,
  libGL,
  libGLU,
  libslirp,
  mkLibretroCore,
  cmake,
  span-lite,
  runCommand,
  zlib,
}:
let
  # Keep these dependencies in sync with the upstream build.
  # https://github.com/JesseTG/melonds-ds/blob/main/cmake/FetchDependencies.cmake
  melonDS-src = fetchFromGitHub {
    owner = "JesseTG";
    repo = "melonDS";
    rev = "16f127dbb587a73371827ce79689c5d237c4b59b";
    hash = "sha256-55LrwWBPljMMoTOKsmZIBiVICFNm9Gr/GJlCvdKWUkA=";
  };
  libretro-common-src = fetchFromGitHub {
    owner = "libretro";
    repo = "libretro-common";
    rev = "fa8a1b572a444fcb552007019f8caf68281108aa";
    hash = "sha256-kI0hHiEr64wKvMF4di3rUMwoM2dEjEzpSPHFNILj6oE=";
  };
  embed-binaries-src = fetchFromGitHub {
    owner = "andoalon";
    repo = "embed-binaries";
    rev = "078b62beba97e8192c99bfb16d5e17220cfc7598";
    hash = "sha256-EkK+ZCbrZ2Y9wJ864OIwRWDfHcmxzKMco0QAkLOQOwY=";
  };
  pntr-src = fetchFromGitHub {
    owner = "robloach";
    repo = "pntr";
    rev = "a47fe167703b0ac3bfad00785b20b0dce6712509";
    hash = "sha256-DWYL0TI1UetbUD0qr/f0VZSu1JJvrBzqqT+m6ZfWraw=";
  };
  yamc-src = fetchFromGitHub {
    owner = "yohhoy";
    repo = "yamc";
    rev = "4e015a7e8eb0d61c34e6928676c8c78881a72d73";
    hash = "sha256-J5wAqF5yQ5KYArJJyKzaqscWsXq+KAPKXybYfVgasXs=";
  };
  zlib-src = runCommand "zlib-${zlib.version}-source" { } ''
    mkdir -p $out
    tar -xf ${zlib.src} -C $out --strip-components=1
  '';
in
mkLibretroCore (finalAttrs: {
  core = "melondsds";
  version = "1.4.0";

  src = fetchFromGitHub {
    owner = "JesseTG";
    repo = "melonds-ds";
    tag = "v${finalAttrs.version}";
    hash = "sha256-bgtpomn/NnrxbuwSRfkWAcdG7AIZZAvTwK7sbveT3NM=";
  };

  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "find_package(Git REQUIRED)" ""

    substituteInPlace src/libretro/CMakeLists.txt \
      --replace-fail "include(embed-binaries)" "include(${embed-binaries-src}/cmake/embed-binaries.cmake)"
  '';

  makefile = "";
  extraBuildInputs = [
    libGL
    libGLU
  ];
  extraNativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];
  cmakeEntries = {
    ENABLE_LTO_RELEASE = false; # https://gcc.gnu.org/bugzilla/show_bug.cgi?id=121831
    CMAKE_POLICY_VERSION_MINIMUM = "3.5"; # required by yamc

    FETCHCONTENT_SOURCE_DIR_MELONDS = "${melonDS-src}";
    FETCHCONTENT_SOURCE_DIR_LIBRETRO-COMMON = "${libretro-common-src}";
    FETCHCONTENT_SOURCE_DIR_EMBED-BINARIES = "${embed-binaries-src}";
    FETCHCONTENT_SOURCE_DIR_GLM = "${glm.src}";
    FETCHCONTENT_SOURCE_DIR_ZLIB = "${zlib-src}";
    FETCHCONTENT_SOURCE_DIR_LIBSLIRP = "${libslirp.src}";
    FETCHCONTENT_SOURCE_DIR_PNTR = "${pntr-src}";
    FETCHCONTENT_SOURCE_DIR_FMT = "${fmt.src}";
    FETCHCONTENT_SOURCE_DIR_YAMC = "${yamc-src}";
    FETCHCONTENT_SOURCE_DIR_SPAN-LITE = "${span-lite.src}";
    FETCHCONTENT_SOURCE_DIR_DATE = "${howard-hinnant-date.src}";
  };

  postBuild = "cd src/libretro";

  meta = {
    description = "A remake of the libretro MelonDS core";
    homepage = "https://github.com/JesseTG/melonds-ds";
    changelog = "https://github.com/JesseTG/melonds-ds/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
  };
})
