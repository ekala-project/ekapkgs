{
  fetchFromGitHub,
  glib,
  gobject-introspection,
  meson,
  ninja,
  pkg-config,
  lib,
  stdenv,
  libxmlb,
  gtk3,
  gtk-layer-shell,
  gstreamer,
  gvfs,
  cinnamon-desktop,
  xapp,
  xapp-symbolic-icons,
  xdg-user-dirs,
  libexif,
  json-glib,
  exempi,
  intltool,
  shared-mime-info,
  cinnamon-translations,
  libgsf,
  python3,
  wayland,
}:

let
  pythonEnv = python3.withPackages (
    pp: with pp; [
      pycairo
      pygobject3
      python-xapp
    ]
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "nemo";
  version = "6.8.6";

  src = fetchFromGitHub {
    owner = "linuxmint";
    repo = "nemo";
    rev = finalAttrs.version;
    hash = "sha256-WqPr6/LVo9NIGmsjvA6HqUqjX+uyBOh+x6arBEFtcbI=";
  };

  patches = [
    ./load-extensions-from-env.patch
  ];

  outputs = [
    "out"
    "dev"
    "man"
  ];

  buildInputs = [
    glib
    gtk3
    gtk-layer-shell
    gstreamer
    gstreamer.plugins-base
    cinnamon-desktop
    libxmlb
    pythonEnv
    xapp
    libexif
    exempi
    gvfs
    libgsf
    json-glib
    wayland
  ];

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    pkg-config
    ninja
    gtk3.wrapGAppsHook
    intltool
    shared-mime-info
    gobject-introspection
  ];

  # Based on Mint's debian/rules.
  mesonEntries.gtk_layer_shell = true;

  mesonFlags = [
    "--localedir=${cinnamon-translations}/share/locale"
  ];

  preFixup = ''
    gappsWrapperArgs+=(
       --prefix XDG_DATA_DIRS : "${
         lib.makeSearchPath "share" [
           xapp
           xapp-symbolic-icons
         ]
       }"
       --prefix PATH : "${
         lib.makeBinPath [
           xdg-user-dirs
         ]
       }"
    )
  '';

  passthru.extensiondir = "lib/nemo/extensions-3.0";

  meta = {
    homepage = "https://github.com/linuxmint/nemo";
    description = "File browser for Cinnamon";
    license = [
      lib.licenses.gpl2
      lib.licenses.lgpl2
    ];
    platforms = lib.platforms.linux;
    mainProgram = "nemo";
  };
})
