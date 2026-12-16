{
  lib,
  sdl2-compat,
  fetchFromGitHub,
  flac,
  fluidsynth,
  libmodplug,
  libogg,
  libvorbis,
  mpg123,
  opusfile,
  pkg-config,
  stdenv,
  wavpack,
  libxmp,
  game-music-emu,
  # Boolean flags
  enableSdltest ? (!stdenv.hostPlatform.isDarwin),
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "SDL2_mixer";
  version = "2.8.2";

  src = fetchFromGitHub {
    owner = "libsdl-org";
    repo = "SDL_mixer";
    tag = "release-${finalAttrs.version}";
    hash = "sha256-ln2RncnKbHIqvFia/ZlnbOGoVDJV8gF3538Wft3/wrw=";
  };

  nativeBuildInputs = [
    sdl2-compat
    pkg-config
  ];

  propagatedBuildInputs = [
    sdl2-compat
    flac
    fluidsynth
    libmodplug
    libogg
    libvorbis
    mpg123
    opusfile
    wavpack
    libxmp
    game-music-emu
  ];

  outputs = [
    "out"
    "dev"
  ];

  strictDeps = true;

  configureFlags = [
    (lib.enableFeature false "music-mod-modplug-shared")
    (lib.enableFeature false "music-mp3-mpg123-shared")
    (lib.enableFeature false "music-opus-shared")
    (lib.enableFeature false "music-midi-fluidsynth-shared")
    (lib.enableFeature enableSdltest "sdltest")
  ];

  # SDL2_mixer is the SDL2 line; 3.x is SDL3_mixer, a separate library
  passthru.ekapkgs-update.semver-strategy = "minor";

  meta = {
    homepage = "https://github.com/libsdl-org/SDL_mixer";
    description = "SDL multi-channel audio mixer library";
    license = lib.licenses.zlib;
    platforms = lib.platforms.unix;
  };
})
