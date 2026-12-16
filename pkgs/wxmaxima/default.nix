{
  lib,
  stdenv,
  fetchFromGitHub,
  gtk3,
  cmake,
  gettext,
  maxima,
  wxwidgets,
  adwaita-icon-theme,
  glib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "wxmaxima";
  version = "26.12.0";

  src = fetchFromGitHub {
    owner = "wxMaxima-developers";
    repo = "wxmaxima";
    rev = "Version-${finalAttrs.version}";
    hash = "sha256-jO4ibjcYOT4D1NigZ0PJiEpkxeevXUrczdo8vxT+Jl4=";
  };

  buildInputs = [
    wxwidgets
    maxima
    # So it won't embed svg files into headers.
    adwaita-icon-theme
    # So it won't crash under Sway.
    glib
  ];

  nativeBuildInputs = [
    gtk3.wrapGAppsHook
    cmake
    cmake.configurePhaseHook
    gettext
    # wx-config must be on PATH for FindwxWidgets
    wxwidgets
  ];

  cmakeEntries = {
    wxWidgets_LIBRARIES = "${wxwidgets}/lib";
    # wxwidgets is built with --disable-webview; autodetection misses that
    WXM_DISABLE_WEBVIEW = true;
  };

  preConfigure = ''
    gappsWrapperArgs+=(--prefix PATH ":" ${maxima}/bin)
  '';

  meta = {
    description = "Cross platform GUI for the computer algebra system Maxima";
    mainProgram = "wxmaxima";
    license = lib.licenses.gpl2;
    homepage = "https://wxmaxima-developers.github.io/wxmaxima/";
    platforms = lib.platforms.linux;
  };
})
