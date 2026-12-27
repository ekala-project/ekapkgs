{
  lib,
  stdenv,
  fetchFromGitLab,
  autoconf-archive,
  autoreconfHook,
  makeWrapper,
  pkg-config,
  glib,
  gstreamer,
  versionCheckHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "v4l2-relayd";
  version = "0.2.0";

  src = fetchFromGitLab {
    owner = "vicamo";
    repo = "v4l2-relayd";
    tag = "upstream/${finalAttrs.version}";
    hash = "sha256-kgCVuUvgS7yXEh7DRcZUI0gfuHKwLgUS+FDxR8u//U0=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    autoconf-archive
    autoreconfHook
    makeWrapper
    pkg-config
  ];

  buildInputs = [
    glib
    gstreamer
    gstreamer.plugins-base
    gstreamer.plugins-good
  ];

  preAutoreconf = "mkdir -p m4";

  # Leave device setup to the host. The bundled units assume /usr/bin.
  configureFlags = [
    "--without-systemdsystemunitdir"
    "--without-systemdsystemgeneratordir"
    "--without-modulesloaddir"
  ];

  # The daemon loads appsrc, appsink and v4l2sink at runtime. Keep the
  # service's plugin path for camera-specific sources such as icamerasrc.
  postInstall = ''
    wrapProgram "$out/bin/v4l2-relayd" \
      --suffix GST_PLUGIN_SYSTEM_PATH_1_0 : "$GST_PLUGIN_SYSTEM_PATH_1_0"
  '';

  doInstallCheck = true;

  nativeInstallCheckInputs = [ versionCheckHook ];

  versionCheckProgramArg = "--version";

  passthru.ekapkgs-update.version-regex = "^upstream/([0-9]+\\.[0-9]+\\.[0-9]+)$";

  meta = {
    description = "Relay GStreamer video sources to virtual V4L2 devices";
    homepage = "https://gitlab.com/vicamo/v4l2-relayd";
    mainProgram = "v4l2-relayd";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
  };
})
