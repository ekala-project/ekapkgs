{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  python3,
  ibus,
  pkg-config,
  gtk3,
  m17n_lib,
  gobject-introspection,
}:

let
  python = python3.withPackages (
    ps: with ps; [
      pygobject3
      dbus-python
    ]
  );
in

stdenv.mkDerivation (finalAttrs: {
  pname = "ibus-typing-booster";
  version = "2.31.6";

  src = fetchFromGitHub {
    owner = "mike-fabian";
    repo = "ibus-typing-booster";
    tag = finalAttrs.version;
    hash = "sha256-60pxAktMr4xzmIHQWHZAIo+W0VTwh/3vw/X0wds/3F4=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
    gtk3.wrapGAppsHook
    gobject-introspection
    python
  ];

  buildInputs = [
    python
    ibus
    gtk3
    m17n_lib
  ];

  preFixup = ''
    gappsWrapperArgs+=(--prefix LD_LIBRARY_PATH : "${m17n_lib}/lib")
  '';

  meta = {
    homepage = "https://mike-fabian.github.io/ibus-typing-booster/";
    description = "Completion input method for faster typing";
    mainProgram = "emoji-picker";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
  };
})
