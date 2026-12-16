{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  boost,
  freetype,
  libuuid,
  ois,
  libGL,
  libGLU,
  libx11,

  withOgre ? false,
  ogre,
}:

let
  renderSystem = if withOgre then "3" else "4";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "mygui";
  version = "3.4.4";

  strictDeps = true;

  src = fetchFromGitHub {
    owner = "MyGUI";
    repo = "mygui";
    tag = "MyGUI${finalAttrs.version}";
    hash = "sha256-OeRdC5nvTc0euvh0xRN0YZnVftpOgW7S6LSIq3ZEjZ8=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
  ];

  buildInputs = [
    boost
    freetype
    libuuid
    ois
  ]
  ++ lib.optionals withOgre [
    ogre
  ]
  ++ lib.optionals (!withOgre && stdenv.hostPlatform.isLinux) [
    libGL
    libGLU
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libx11
  ];

  # Tools are disabled due to compilation failures.
  cmakeEntries = {
    MYGUI_BUILD_DEMOS = false;
    MYGUI_BUILD_TOOLS = false;
    MYGUI_DONT_USE_OBSOLETE = true;
    MYGUI_RENDERSYSTEM = renderSystem;
  };

  # MyGUI 3.5 breaks API used by openmw (e.g. 3-arg ILayerNode::addToRenderItem); stay on 3.4.x
  passthru.ekapkgs-update.version-regex = "^MyGUI(3\\.4\\.[0-9]+)$";

  meta = {
    homepage = "http://mygui.info/";
    changelog = "https://github.com/MyGUI/mygui/releases/tag/MyGUI${finalAttrs.version}";
    description = "Library for creating GUIs for games and 3D applications";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;

    # error: implicit instantiation of undefined template 'std::char_traits'
    badPlatforms = lib.platforms.darwin;
  };
})
