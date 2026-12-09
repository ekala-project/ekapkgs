{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  meson,
  ninja,
  xxd,
  gettext,
  intltool,
  gtk4,
  lcms2,
  exiv2,
  libshumate,
  ffmpeg,
  ffmpegthumbnailer,
  fbida ? null,
  libarchive,
  djvulibre,
  libheif,
  openjpeg,
  libjxl,
  libraw,
  lua ? null,
  poppler,
  libspelling,
  libtiff,
  libwebp,
  gphoto2,
  imagemagick,
  yad,
  exiftool,
  zenity,
  libnotify,
  doxygen,
  openexr ? null,
  cfitsio ? null,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "geeqie";
  version = "3.5";

  src = fetchFromGitHub {
    owner = "BestImageViewer";
    repo = "geeqie";
    tag = "v${finalAttrs.version}";
    hash = "sha256-V3IXW+V/YZsswg+VlITMNraKN6MeDFGxyIUFUpP+5xo=";
  };

  postPatch = ''
    patchShebangs .
  '';

  nativeBuildInputs = [
    pkg-config
    gettext
    intltool
    gtk4.wrapGAppsHook
    doxygen
    meson
    meson.configurePhaseHook
    ninja
    xxd
  ];

  buildInputs = [
    gtk4
    lcms2
    exiv2
    ffmpeg.headless
    ffmpegthumbnailer
    libarchive
    djvulibre
    libheif
    openjpeg
    libjxl
    libraw
    poppler
    libspelling
    libshumate
    libtiff
    libwebp
  ]
  ++ lib.optional (lua != null) lua.v5_3
  ++ lib.optional (openexr != null) openexr
  ++ lib.optional (cfitsio != null) cfitsio;

  mesonFeatures = {
    # needs fop, pdfoutline and the DocBook XSL-FO stylesheet
    help_pdf = false;
  };

  postInstall = ''
    # Install bash completions in correct location
    sed -i $out/lib/geeqie/geeqie-rotate \
        -e '1 a export PATH=${
          lib.makeBinPath [
            exiv2
          ]
        }:$PATH'
    sed -i $out/lib/geeqie/geeqie-resize-image \
        -e '1 a export PATH=${
          lib.makeBinPath [
            imagemagick
            yad
          ]
        }:$PATH'
    sed -i $out/lib/geeqie/geeqie-tethered-photography \
        -e '1 a export PATH=${
          lib.makeBinPath [
            gphoto2
            zenity
            libnotify
          ]
        }:$PATH'
    sed -i $out/lib/geeqie/geeqie-camera-import \
        -e '1 a export PATH=${
          lib.makeBinPath [
            gphoto2
            zenity
          ]
        }:$PATH'
    sed -i $out/lib/geeqie/geeqie-export-jpeg \
        -e '1 a export PATH=${
          lib.makeBinPath [
            zenity
            exiv2
            exiftool
            lcms2
          ]
        }:$PATH'
  '';

  meta = {
    description = "Lightweight GTK based image viewer";
    mainProgram = "geeqie";

    longDescription = ''
      Geeqie is a lightweight GTK based image viewer for Unix like
      operating systems.  It features: EXIF, IPTC and XMP metadata
      browsing and editing interoperability; easy integration with other
      software; geeqie works on files and directories, there is no need to
      import images; fast preview for many raw image formats; tools for
      image comparison, sorting and managing photo collection.  Geeqie was
      initially based on GQview.
    '';

    license = lib.licenses.gpl2Plus;

    homepage = "https://www.geeqie.org/";
    changelog = "https://github.com/BestImageViewer/geeqie/blob/${finalAttrs.src.tag}/NEWS";

    platforms = lib.platforms.linux;
  };
})
