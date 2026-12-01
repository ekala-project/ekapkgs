{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  removeReferencesTo,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  version = "0.6.6";
  pname = "game-music-emu";

  src = fetchFromGitHub {
    owner = "libgme";
    repo = "game-music-emu";
    tag = finalAttrs.version;
    hash = "sha256-glkYK9mb5cwO/1O+MW6iZEeZRu65uXfeQ/g8mV9cmdU=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    removeReferencesTo
  ];

  buildInputs = [ zlib ];

  disallowedReferences = [ stdenv.cc.cc ];

  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    remove-references-to -t ${stdenv.cc.cc} "$(readlink -f $out/lib/libgme.so)"
  '';

  meta = {
    homepage = "https://github.com/libgme/game-music-emu/";
    description = "Collection of video game music file emulators";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.all;
  };
})
