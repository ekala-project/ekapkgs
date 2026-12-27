{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  gstreamer,
  ipu7-camera-hal,
  cameraHal ? ipu7-camera-hal,
  libdrm,
  libva,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "icamerasrc-${cameraHal.ipuVersion}";
  version = "20260629_2";

  src = fetchFromGitHub {
    owner = "intel";
    repo = "icamerasrc";
    tag = finalAttrs.version;
    hash = "sha256-AJCkHEXKQZUNxYCOdtGXimlKwDVjAR+2qnIT1nUkIPw=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [
    cameraHal
    gstreamer
    gstreamer.plugins-base
    gstreamer.plugins-bad
    libdrm
    libva
  ];

  env.CHROME_SLIM_CAMHAL = "ON";

  # Upstream uses gst/video/video.h without requesting its pkg-config module.
  postPatch = ''
    substituteInPlace configure.ac \
      --replace-fail 'gstreamer-controller-1.0 >=' 'gstreamer-video-1.0 gstreamer-controller-1.0 >='
  '';

  configureFlags = [ "--enable-gstdrmformat=yes" ];

  passthru = {
    inherit (cameraHal) ipuVersion;
    # Track the date-based releases shared with Intel's camera HAL.
    ekapkgs-update.version-regex = "^(20[0-9]{6}(?:_[0-9]+)?)$";
  };

  meta = {
    description = "GStreamer camera source for Intel ${cameraHal.ipuVersion} MIPI cameras";
    homepage = "https://github.com/intel/icamerasrc";
    license = lib.licenses.lgpl21Plus;
    inherit (cameraHal.meta) platforms;
  };
})
