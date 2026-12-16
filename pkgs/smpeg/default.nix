{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  sdl12-compat,
  autoconf,
  automake,
  libtool,
  m4,
  pkg-config,
  makeWrapper,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "smpeg";
  version = "0.4.5";

  src = fetchFromGitHub {
    owner = "icculus";
    repo = "smpeg";
    tag = "release_${builtins.replaceStrings [ "." ] [ "_" ] finalAttrs.version}";
    sha256 = "sha256-nq/i7cFGpJXIuTwN/ScLMX7FN8NMdgdsRM9xOD3uycs=";
  };

  patches = lib.optionals (!stdenv.hostPlatform.isDarwin) [ ./libx11.patch ] ++ [
    ./format.patch
    ./gcc6.patch
    # These patches remove use of the `register` storage class specifier,
    # allowing smpeg to build with clang 16, which defaults to C++17.
    (fetchpatch {
      url = "https://github.com/icculus/smpeg/commit/cc114ba0dd8644c0d6205bbce2384781daeff44b.patch";
      hash = "sha256-GxSD82j05pw0r2SxmPYAe/BXX4iUc+iHWhB9Ap4GzfA=";
    })
    (fetchpatch {
      url = "https://github.com/icculus/smpeg/commit/b369feca5bf99d6cff50d8eb316395ef48acf24f.patch";
      hash = "sha256-U+a6dbc5cm249KlUcf4vi79yUiT4hgEvMv522K4PqUc=";
    })
  ];

  postPatch = ''
    substituteInPlace video/gdith.cpp \
      --replace 'register int' 'int' \
      --replace 'register Uint16' 'Uint16'
  '';

  configureFlags = [
    "--enable-gtk-player=no"
    "--enable-opengl-player=no"
  ];

  nativeBuildInputs = [
    autoconf
    automake
    libtool
    m4
    pkg-config
    makeWrapper
  ];

  buildInputs = [
    sdl12-compat
  ];

  outputs = [
    "out"
    "dev"
  ];

  preConfigure = ''
    touch NEWS AUTHORS ChangeLog
    sh autogen.sh
  '';

  postInstall = ''
    sed -i -e 's,"sdl12-compat.h",<sdl12-compat/sdl12-compat.h>,' \
    -e 's,"SDL_mutex.h",<sdl12-compat/SDL_mutex.h>,' \
    -e 's,"SDL_audio.h",<sdl12-compat/SDL_audio.h>,' \
    -e 's,"SDL_thread.h",<sdl12-compat/SDL_thread.h>,' \
    -e 's,"SDL_types.h",<sdl12-compat/SDL_types.h>,' \
      $dev/include/smpeg/*.h

    moveToOutput bin/smpeg-config "$dev"

    wrapProgram $dev/bin/smpeg-config \
      --prefix PATH ":" "${pkg-config}/bin" \
      --prefix PKG_CONFIG_PATH ":" "${lib.getDev sdl12-compat}/lib/pkgconfig"
  '';

  # smpeg is the 0.4 line for SDL 1.2; 2.x is smpeg2 for SDL2
  passthru.ekapkgs-update.semver-strategy = "minor";

  meta = {
    homepage = "https://icculus.org/smpeg/";
    description = "MPEG decoding library";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.unix;
  };
})
