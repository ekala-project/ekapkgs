{
  lib,
  stdenv,
  fetchurl,
  fetchFromGitHub,
  cmake,
  pkg-config,
  extra-cmake-modules,
  boost,
  python3,
  fcitx5,
  zstd,
}:

let
  tableVer = "20240108";
  table = fetchurl {
    url = "https://download.fcitx-im.org/data/table-${tableVer}.tar.zst";
    hash = "sha256-Pp2HsEo5PxMXI0csjqqGDdI8N4o9T2qQBVE7KpWzYUs=";
  };
  arpaVer = "20260629";
  arpa = fetchurl {
    url = "https://download.fcitx-im.org/data/lm_sc.arpa-${arpaVer}.tar.zst";
    hash = "sha256-BoCDM7kXPlN0zyy1r8EtCPViW/mrtTZInKw3b8BfLn8=";
  };
  dictVer = "20260907";
  dict = fetchurl {
    url = "https://download.fcitx-im.org/data/dict-${dictVer}.tar.zst";
    hash = "sha256-+3WheQZeaQ38RVnOGAfLr0++TwERpQBWFb6fQ15rnXY=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "libime";
  version = "1.1.18";

  src = fetchFromGitHub {
    owner = "fcitx";
    repo = "libime";
    tag = finalAttrs.version;
    hash = "sha256-hiTeKTWz73xBz4+gIee0nJSzKN/Xxw1gCYzx1IFGaqs=";
    fetchSubmodules = true;
  };

  prePatch = ''
    ln -s ${table} data/$(stripHash ${table})
    ln -s ${arpa} data/$(stripHash ${arpa})
    ln -s ${dict} data/$(stripHash ${dict})
  '';

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
    python3
  ];

  buildInputs = [
    extra-cmake-modules
    zstd
    boost
    fcitx5
  ];

  meta = {
    description = "Library to support generic input method implementation";
    homepage = "https://github.com/fcitx/libime";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.linux;
  };
})
