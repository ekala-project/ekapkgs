{
  fetchFromGitHub,
  cinnamon-desktop,
  cinnamon-translations,
  colord,
  glib,
  gsettings-desktop-schemas,
  gtk3,
  lcms2,
  libcanberra-gtk3,
  libnotify,
  pkg-config,
  lib,
  stdenv,
  systemdLibs,
  upower,
  cups,
  polkit,
  librsvg,
  libwacom,
  libxi,
  libxext,
  libx11,
  fontconfig,
  tzdata,
  nss,
  libgudev,
  meson,
  ninja,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cinnamon-settings-daemon";
  version = "6.8.3";

  src = fetchFromGitHub {
    owner = "linuxmint";
    repo = "cinnamon-settings-daemon";
    tag = finalAttrs.version;
    hash = "sha256-Hz5pwn8Fc9vNpHMXg133nRgnCS/Kefn7RuDMqt2dByo=";
  };

  buildInputs = [
    cinnamon-desktop
    colord
    gtk3
    glib
    gsettings-desktop-schemas
    lcms2
    libcanberra-gtk3
    libnotify
    systemdLibs
    upower
    cups
    polkit
    librsvg
    libwacom
    libxext
    libx11
    libxi
    fontconfig
    nss
    libgudev
  ];

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    ninja
    gtk3.wrapGAppsHook
    pkg-config
  ];

  outputs = [
    "out"
    "dev"
  ];

  postPatch = ''
    sed "s|/usr/share/zoneinfo|${tzdata}/share/zoneinfo|g" -i plugins/datetime/system-timezone.h
  '';

  # use locales from cinnamon-translations (not using --localedir because datadir is used)
  postInstall = ''
    ln -s ${cinnamon-translations}/share/locale $out/share/locale
  '';

  meta = {
    homepage = "https://github.com/linuxmint/cinnamon-settings-daemon";
    description = "Settings daemon for the Cinnamon desktop";
    license = lib.licenses.gpl2;
    platforms = lib.platforms.linux;
  };
})
