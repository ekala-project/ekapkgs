{
  lib,
  stdenv,
  sdl12-compat,
  autoreconfHook,
  fetchFromGitHub,
  libGL,
  libGLU,
  libx11,
  readline,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "atari800";
  version = "7.2.1";

  src = fetchFromGitHub {
    owner = "atari800";
    repo = "atari800";
    tag = "ATARI800_${lib.replaceStrings [ "." ] [ "_" ] finalAttrs.version}";
    hash = "sha256-cDiEFPE9JPonLdlBcKWZ1FGDMAQwuVihYtshcd8bcyM=";
  };

  nativeBuildInputs = [
    autoreconfHook
    sdl12-compat
  ];

  buildInputs = [
    sdl12-compat
    libGL
    libGLU
    libx11
    readline
    zlib
  ];

  configureFlags = [
    "--target=default"
    (lib.enableFeature true "riodevice")
    (lib.withFeature true "opengl")
    (lib.withFeature true "readline")
    (lib.withFeature true "x")
    (lib.withFeatureAs true "sound" "sdl")
    (lib.withFeatureAs true "video" "sdl")
  ];

  # configure adds -Werror; GCC 15 flags format-truncation in ui_basic.c
  env.NIX_CFLAGS_COMPILE = "-Wno-error=format-truncation";

  meta = {
    homepage = "https://atari800.github.io/";
    description = "Atari 8-bit emulator";
    longDescription = ''
      Atari800 is the emulator of Atari 8-bit computer systems and 5200 game
      console for Unix, Linux, Amiga, MS-DOS, Atari TT/Falcon, MS-Windows, MS
      WinCE, Sega Dreamcast, Android and other systems supported by the sdl12-compat
      library.
    '';
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
  };
})
