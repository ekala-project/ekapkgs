{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  gstreamer,
  gtk3,
  ncurses,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gst123";
  version = "0.5.1";

  src = fetchFromGitHub {
    owner = "swesterfeld";
    repo = "gst123";
    rev = "${finalAttrs.version}";
    hash = "sha256-BRxISOn8+LavD+AyAa5I/i018kQ4e618ZLKdBffsoUE=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    gtk3.wrapGAppsHook
  ];

  buildInputs = [
    gtk3
    ncurses
  ]
  ++ (with gstreamer; [
    gstreamer
    plugins-base
    plugins-good
    plugins-bad
    plugins-ugly
    libav
  ]);

  meta = {
    broken = stdenv.hostPlatform.isDarwin;
    description = "GStreamer based command line media player";
    homepage = "https://space.twc.de/~stefan/gst123.php";
    license = lib.licenses.lgpl2Plus;
    mainProgram = "gst123";
    inherit (ncurses.meta) platforms;
  };
})
