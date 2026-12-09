{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  enet,
  yaml-cpp,
  sdl2-compat,
  SDL2_image,
  SDL2_mixer,
  zlib,
  makeWrapper,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "supermariowar";
  version = "2026-05";

  src = fetchFromGitHub {
    owner = "mmatyas";
    repo = "supermariowar";
    tag = finalAttrs.version;
    hash = "sha256-iqPKHCwI2ywsKwjWrmPZ2TVitbN6KDmzZ23H81HbsQk=";
    fetchSubmodules = true;
  };

  # Upstream fetches its dependencies with FetchContent; use the system ones instead
  postPatch = ''
    cp ${./system-deps.cmake} cmake/BundledDeps.cmake
  '';

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
    makeWrapper
  ];

  buildInputs = [
    enet
    yaml-cpp
    sdl2-compat
    SDL2_image
    SDL2_mixer
    zlib
  ];

  cmakeEntries = {
    BUILD_STATIC_LIBS = false;
    BUILD_TESTS = false;
  };

  postInstall = ''
    mkdir -p $out/bin

    for app in smw smw-leveledit smw-worldedit; do
      makeWrapper $out/games/$app $out/bin/$app \
        --add-flags "--datadir $out/share/games/smw"
    done

    ln -s $out/games/smw-server $out/bin/smw-server
  '';

  meta = {
    description = "Fan-made multiplayer Super Mario Bros. style deathmatch game";
    homepage = "https://github.com/mmatyas/supermariowar";
    changelog = "https://github.com/mmatyas/supermariowar/blob/${finalAttrs.src.rev}/CHANGELOG";
    license = lib.licenses.gpl2Plus;
    mainProgram = "smw";
    platforms = lib.platforms.linux;
  };
})
