{
  lib,
  stdenv,
  fetchFromGitHub,
  gi-docgen,
  gobject-introspection,
  meson,
  ninja,
  pkg-config,
  python3,
  expat,
  glib,
  libxml2,
  # Optional dependencies
  cfitsio,
  fftw,
  imagemagick,
  lcms2,
  libarchive,
  libexif,
  libheif,
  libhwy,
  libimagequant,
  libjpeg,
  libjxl,
  libraw,
  librsvg,
  libspng,
  libtiff,
  libwebp,
  matio,
  openexr,
  openjpeg,
  pango,
  poppler,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "vips";
  version = "8.19.0";

  outputs = [
    "bin"
    "out"
    "man"
    "dev"
    "devdoc"
  ];

  src = fetchFromGitHub {
    owner = "libvips";
    repo = "libvips";
    tag = "v${finalAttrs.version}";
    hash = "sha256-GyaJIJbl7QZZhrl90hsiBJEjNdJtvHLNJO50mEo+tMo=";
    postFetch = ''
      rm -r $out/test/test-suite/images/
    '';
  };

  postPatch = ''
    patchShebangs doc
  '';

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    ninja
    pkg-config
    python3
    gi-docgen
    gobject-introspection
  ];

  buildInputs = [
    glib
    libxml2
    expat

    # Optional dependencies
    cfitsio
    fftw
    imagemagick
    lcms2
    libarchive
    libexif
    libheif
    libhwy
    libimagequant
    libjpeg
    libjxl
    libraw
    librsvg
    libspng
    libtiff
    libwebp
    matio
    openexr
    openjpeg
    pango
    poppler
  ];

  propagatedBuildInputs = [
    glib
  ];

  mesonEntries = {
    docs = true;
  };

  mesonFeatures = {
    pdfium = false;
    nifti = false;
    cgif = false;
    openslide = false;
    # libultrahdr is not packaged
    uhdr = false;
  };

  postFixup = ''
    # Cannot be in postInstall, otherwise _multioutDocs hook in preFixup will move right back.
    moveToOutput "share/doc" "$devdoc"
  '';

  meta = {
    homepage = "https://www.libvips.org/";
    description = "Image processing system for large images";
    license = lib.licenses.lgpl2Plus;
    platforms = lib.platforms.unix;
    mainProgram = "vips";
  };
})
