# satty — screenshot annotation tool
{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  gdk-pixbuf,
  glib,
  gtk4,
  libadwaita,
  libepoxy,
  libGL,
  libxkbcommon,
  copyDesktopItems,
  installShellFiles,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "satty";
  version = "0.23.0";

  src = fetchFromGitHub {
    owner = "Satty-org";
    repo = "Satty";
    tag = "v${finalAttrs.version}";
    hash = "sha256-TYGbFSME0CEdezN5yEB2OXrq8WQ3Wvv9Eb0NIUSCaE4=";
  };

  cargoHash = "sha256-V/lk+wodk3/FNvcIK5JLGqk3P3iruaPRRuT+a3VWP+k=";

  buildFeatures = [ "ci-release" ];

  nativeBuildInputs = [
    copyDesktopItems
    pkg-config
    gtk4.wrapGAppsHook
    installShellFiles
  ];

  buildInputs = [
    gdk-pixbuf
    glib
    gtk4
    libadwaita
    libepoxy
    libGL
  ];

  # The keybinding tests link libxkbcommon (dev-dependency since 0.23.0).
  checkInputs = [ libxkbcommon ];

  postInstall = ''
    install -Dt $out/share/icons/hicolor/scalable/apps/ assets/satty.svg

    installShellCompletion --cmd satty \
      --bash completions/satty.bash \
      --fish completions/satty.fish \
      --zsh completions/_satty
  '';

  desktopItems = [ "satty.desktop" ];

  meta = {
    description = "Screenshot annotation tool inspired by Swappy and Flameshot";
    homepage = "https://github.com/Satty-org/Satty";
    license = lib.licenses.mpl20;
    mainProgram = "satty";
    platforms = lib.platforms.linux;
  };
})
