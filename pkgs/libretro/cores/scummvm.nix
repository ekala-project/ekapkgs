{
  lib,
  fetchFromGitHub,
  libGL,
  libGLU,
  which,
  zip,
  mkLibretroCore,
}:
let
  # Keep these dependencies in sync with the upstream build.
  # https://github.com/libretro/scummvm/blob/e0ddc60bfabb1efdf1e135006c8914ca59d0596c/backends/platform/libretro/dependencies.mk#L8-L14
  libretro-common-src = fetchFromGitHub {
    owner = "libretro";
    repo = "libretro-common";
    rev = "879c8d507b0b52e77e27d759239c2b5df1e26dfd";
    hash = "sha256-9nvZn3SrFHgMIu6VY5uOYpGuLRaWEz1nurYCRY/r/lg=";
  };

  libretro-deps-src = fetchFromGitHub {
    owner = "libretro";
    repo = "libretro-deps";
    rev = "bab7d258c451c0e7cba4b6a79f1b062c13efff38";
    hash = "sha256-7qSTjtOHjJ3Ew0obZxZ8JY2v0kjgu0bg+x2DiCViwM8=";
  };
in
mkLibretroCore {
  core = "scummvm";
  version = "0-unstable-2026-10-22";

  src = fetchFromGitHub {
    owner = "libretro";
    repo = "scummvm";
    rev = "e0ddc60bfabb1efdf1e135006c8914ca59d0596c";
    hash = "sha256-K3p8BQ8FVjN71T+R6UK8o9Lhkr3RNpol4T9+3C+Kmdo=";
  };

  extraBuildInputs = [
    libGL
    libGLU
  ];

  extraNativeBuildInputs = [
    which
    zip
  ];

  preConfigure = "cd backends/platform/libretro";

  preBuild = ''
    mkdir -p deps/libretro-{common,deps}
    cp -a ${libretro-common-src}/* deps/libretro-common
    cp -a ${libretro-deps-src}/* deps/libretro-deps
    chmod -R u+w deps/

    # Fix conflicts with glibc index/rindex functions
    sed -i 's/\bindex\b/faad_index/g; s/\brindex\b/faad_rindex/g' deps/libretro-deps/libfaad/libfaad/common.h

    patchShebangs ./scripts/*
  '';

  makefile = "Makefile";

  meta = {
    description = "Libretro port of ScummVM";
    homepage = "https://github.com/libretro/scummvm";
    license = lib.licenses.gpl2Only;
  };
}
