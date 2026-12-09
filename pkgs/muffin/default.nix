{
  stdenv,
  lib,
  fetchFromGitHub,
  replaceVars,
  cairo,
  cinnamon-desktop,
  dbus,
  desktop-file-utils,
  egl-wayland,
  glib,
  gobject-introspection,
  graphene,
  gtk3,
  json-glib,
  libcanberra,
  libdrm,
  libgbm,
  libgnomekbd,
  libgudev,
  libinput,
  libstartup_notification,
  libwacom,
  libxcvt,
  libxdamage,
  libxkbcommon,
  libxtst,
  mesa-gl-headers,
  meson,
  ninja,
  pipewire,
  pkg-config,
  python3,
  udev,
  wayland,
  wayland-protocols,
  wayland-scanner,
  xwayland,
  zenity,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "muffin";
  version = "6.8.7";

  outputs = [
    "out"
    "dev"
    "man"
  ];

  src = fetchFromGitHub {
    owner = "linuxmint";
    repo = "muffin";
    rev = finalAttrs.version;
    hash = "sha256-uiNT5iboptvuoiiDpNiQCFVadeFCqqG3JJqtJm0KBCg=";
  };

  patches = [
    # Upstream calls xenity, a drop-in replacement for zenity 3.44 (GTK3)
    (replaceVars ./fix-paths.patch {
      inherit zenity;
    })
  ];

  nativeBuildInputs = [
    desktop-file-utils
    meson
    meson.configurePhaseHook
    ninja
    pkg-config
    python3
    gtk3.wrapGAppsHook
    libxcvt # for cvt command
    gobject-introspection
    wayland-scanner
  ];

  buildInputs = [
    cairo
    cinnamon-desktop
    dbus
    egl-wayland
    glib
    gtk3
    libcanberra
    libdrm
    libgbm
    libgnomekbd
    libgudev
    libinput
    libstartup_notification
    libwacom
    libxcvt
    libxdamage
    libxkbcommon
    pipewire
    udev
    wayland
    wayland-protocols
    xwayland
  ];

  propagatedBuildInputs = [
    # required for pkg-config to detect muffin-clutter
    json-glib
    libxtst
    graphene
    mesa-gl-headers
  ];

  mesonEntries = {
    # Based on Mint's debian/rules.
    wayland_eglstream = true;
    xwayland_path = lib.getExe xwayland;
    udev_dir = "${placeholder "out"}/lib/udev";
  };

  postPatch = ''
    patchShebangs src/backends/native/gen-default-modes.py
  '';

  meta = {
    homepage = "https://github.com/linuxmint/muffin";
    description = "Window management library for the Cinnamon desktop (libmuffin) and its sample WM binary (muffin)";
    mainProgram = "muffin";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
  };
})
