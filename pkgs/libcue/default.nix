{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  bison,
  flex,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libcue";
  version = "2.4.4";

  src = fetchFromGitHub {
    owner = "lipnitsk";
    repo = "libcue";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0nHuYYuWDJj64AbwcY7MM0sUJbabQI+K/kLd2IEwWj8=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    bison
    flex
  ];

  doCheck = true;

  meta = {
    description = "CUE Sheet Parser Library";
    homepage = "https://github.com/lipnitsk/libcue";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.unix;
  };
})
