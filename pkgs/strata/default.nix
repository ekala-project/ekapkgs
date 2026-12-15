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
  coreutils,
  python3,
  shared-mime-info,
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

  # Commands strata runs (sleep, date, mv, ...) are only taken from trusted
  # system directories plus this list; the sandbox has no /usr/bin or
  # /run/current-system
  env.STRATA_TRUSTED_COMMAND_PATH = lib.makeBinPath [ coreutils ];

  nativeCheckInputs = [ shared-mime-info ];

  preCheck = ''
    # Media families come from the MIME database
    export XDG_DATA_DIRS="${shared-mime-info}/share''${XDG_DATA_DIRS:+:$XDG_DATA_DIRS}"
    # The scripted file provider fixtures run /usr/bin/python3
    substituteInPlace src/ui/file_providers/tests.rs \
      --replace-fail '"/usr/bin/python3"' '"${python3.interpreter}"'
  '';

  # Upstream also tags -rc.N and -nightly.YYYYMMDD prereleases; only track stable releases
  passthru.ekapkgs-update.version-regex = "^v([0-9]+\\.[0-9]+\\.[0-9]+)$";

  meta = {
    description = "A fast, keyboard-first file manager for Linux";
    homepage = "https://github.com/lgse/strata";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "strata";
  };
})
