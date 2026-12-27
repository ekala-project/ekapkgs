{
  lib,
  stdenv,
  fetchFromGitLab,
  # base build deps
  meson,
  pkg-config,
  ninja,
  # docs build deps
  python3,
  doxygen,
  graphviz,
  # GI build deps
  gobject-introspection,
  # runtime deps
  glib,
  systemd,
  lua,
  pipewire,
  # options
  enableDocs ? true,
  enableGI ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "wireplumber";
  version = "0.5.19";

  outputs = [
    "out"
    "dev"
  ]
  ++ lib.optional enableDocs "doc";

  src = fetchFromGitLab {
    domain = "gitlab.freedesktop.org";
    owner = "pipewire";
    repo = "wireplumber";
    tag = finalAttrs.version;
    hash = "sha256-M+cgWxuokT9xy5A6M8r/zbFb8AutOBuWY7CNBqS24vU=";
  };

  strictDeps = true;

  separateDebugInfo = true;

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    pkg-config
    ninja
  ]
  ++ lib.optionals enableDocs [
    graphviz
  ]
  ++ lib.optionals enableGI [
    gobject-introspection
  ]
  ++ lib.optionals (enableDocs || enableGI) [
    doxygen
    (python3.pythonOnBuildForHost.withPackages (
      ps:
      with ps;
      lib.optionals enableDocs [
        sphinx
        sphinx-rtd-theme
        breathe
      ]
      ++ lib.optionals enableGI [ lxml ]
    ))
  ];

  buildInputs = [
    glib
    systemd
    lua.v5_5
    pipewire
  ];

  mesonEntries = {
    system-lua = true;
    systemd-system-service = true;
    systemd-system-unit-dir = "${placeholder "out"}/lib/systemd/system";
    sysconfdir = "/etc";
  };

  mesonFeatures = {
    elogind = false;
    doc = enableDocs;
    introspection = enableGI;
  };

  meta = {
    description = "Modular session / policy manager for PipeWire";
    homepage = "https://pipewire.org";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
})
