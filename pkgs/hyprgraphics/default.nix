{
  lib,
  gcc15Stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  cairo,
  dejavu_fonts,
  file,
  giflib,
  hyprutils,
  libGL,
  libdrm,
  libheif,
  libjpeg,
  libjxl,
  librsvg,
  libspng,
  libwebp,
  makeFontsConf,
  pango,
  pixman,
}:

gcc15Stdenv.mkDerivation (finalAttrs: {
  pname = "hyprgraphics";
  version = "0.8.0";

  src = fetchFromGitHub {
    owner = "hyprwm";
    repo = "hyprgraphics";
    tag = "v${finalAttrs.version}";
    hash = "sha256-AbJVB88enocK6i0rtpWI/qodiyurre5bal710sAFj+A=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
  ];

  buildInputs = [
    cairo
    file
    giflib
    hyprutils
    libGL
    libdrm
    libheif
    libjpeg
    libjxl
    librsvg
    libspng
    libwebp
    pango
    pixman
  ];

  outputs = [
    "out"
    "dev"
  ];

  doCheck = true;

  # Text rendering tests need a usable fontconfig setup
  env.FONTCONFIG_FILE = makeFontsConf { fontDirectories = [ dejavu_fonts ]; };

  meta = {
    homepage = "https://github.com/hyprwm/hyprgraphics";
    changelog = "https://github.com/hyprwm/hyprgraphics/releases/tag/v${finalAttrs.version}";
    description = "Cpp graphics library for Hypr* ecosystem";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
  };
})
