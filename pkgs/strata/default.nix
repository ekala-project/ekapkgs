{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  glib,
  gtk4,
  gdk-pixbuf,
  gtksourceview5,
  gstreamer,
  cairo,
  pango,
  poppler,
  fontconfig,
  libseccomp,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "strata";
  version = "1.2.2";

  src = fetchFromGitHub {
    owner = "lgse";
    repo = "strata";
    tag = "v${finalAttrs.version}";
    hash = "sha256-V5FcVvY099hyylEcTWkPckslHhXsYIJLfgh3zlO+dGY=";
  };

  cargoHash = "sha256-Rju62A+SzBo03iD82iwCK2s5nogeyE8yMhpZ0svKxDs=";

  nativeBuildInputs = [
    pkg-config
    glib.dev
    gtk4.wrapGAppsHook
  ];

  buildInputs = [
    glib
    gtk4
    gdk-pixbuf
    gtksourceview5
    cairo
    pango
    poppler
    fontconfig
    libseccomp
    gstreamer.plugins-base
    gstreamer.plugins-good
  ];

  # The unit tests need the test hooks of the workspace crates
  # (`compile_error!` otherwise); upstream CI tests with this feature too
  checkFeatures = [ "test-support" ];

  meta = {
    description = "A fast, keyboard-first file manager for Linux";
    homepage = "https://github.com/lgse/strata";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "strata";
  };
})
