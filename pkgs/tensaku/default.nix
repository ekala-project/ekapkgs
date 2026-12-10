{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  gtk4,
  libadwaita,
  libepoxy,
  libGL,
  libxkbcommon,
  fontconfig,
  gtk4-layer-shell,
  wayland,
  gdk-pixbuf,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tensaku";
  version = "0.30.0";

  src = fetchFromGitHub {
    owner = "jondkinney";
    repo = "tensaku";
    tag = "v${finalAttrs.version}";
    hash = "sha256-3RSFQ8cIvc2k6qI2NcMkwf4nHE7/2Mxhm5S86saa9sM=";
  };

  cargoHash = "sha256-t+cm0gnlvwz520DA86kOP6U+M3GQd3nh+fVTVvTI3gQ=";

  nativeBuildInputs = [
    pkg-config
    gtk4.wrapGAppsHook
  ];

  buildInputs = [
    gtk4
    libadwaita
    libepoxy
    libGL
    libxkbcommon
    fontconfig
    gtk4-layer-shell
    wayland
    gdk-pixbuf
  ];

  meta = {
    description = "Modern screenshot annotation tool for Wayland";
    homepage = "https://github.com/jondkinney/tensaku";
    license = lib.licenses.mpl20;
    platforms = lib.platforms.linux;
    mainProgram = "tensaku";
  };
})
