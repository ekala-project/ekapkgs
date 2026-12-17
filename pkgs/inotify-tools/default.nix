{
  lib,
  stdenv,
  fetchFromGitHub,
  cargo,
  rustc,
  rustPlatform,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "inotify-tools";
  version = "4.26.298";

  src = fetchFromGitHub {
    repo = "inotify-tools";
    owner = "inotify-tools";
    tag = finalAttrs.version;
    hash = "sha256-NsEVCLXA+KXyU2ivLNv+edE4WbO84q7X6kkTyX6wyec=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs) pname version src;
    hash = "sha256-KPbnEx2QmHBHMpwrT6MJkjfKldWqEEfiLDiHlbiGMD4=";
  };

  # packaging/version.sh derives the patch version from the git history,
  # which isn't available; stamp the full version like `make dist` does.
  postPatch = ''
    echo ${finalAttrs.version} > VERSION
  '';

  nativeBuildInputs = [
    cargo
    rustc
    rustPlatform.cargoSetupHook
  ];

  makeFlags = [
    "prefix=${placeholder "out"}"
    "ENABLE_STATIC=0"
  ];

  meta = {
    homepage = "https://github.com/inotify-tools/inotify-tools/wiki";
    description = "C library and CLI tools providing a simple interface to inotify";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
  };
})
