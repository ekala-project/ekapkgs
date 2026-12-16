{
  stdenv,
  lib,
  fetchFromGitHub,
  pkg-config,
  meson,
  ninja,
  gobject-introspection,
  libyaml,
  rpm,
  file,
  glib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libmodulemd";
  version = "2.15.3";

  outputs = [
    "bin"
    "out"
    "dev"
    "man"
  ];

  src = fetchFromGitHub {
    owner = "fedora-modularity";
    repo = "libmodulemd";
    tag = "libmodulemd-${finalAttrs.version}";
    sha256 = "sha256-mmaW0Yxn4c3FxzSbHoFbamQoza15/4hJx3zbMcm3NYw=";
  };

  nativeBuildInputs = [
    pkg-config
    meson
    meson.configurePhaseHook
    ninja
    gobject-introspection
  ];

  buildInputs = [
    libyaml
    rpm
    file
    glib
  ];

  mesonEntries = {
    with_py3 = false;
    # gtk-doc is not found as a host dependency under strictDeps
    with_docs = false;
  };

  meta = {
    description = "C Library for manipulating module metadata files";
    mainProgram = "modulemd-validator";
    homepage = "https://github.com/fedora-modularity/libmodulemd";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
