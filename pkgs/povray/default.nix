{
  lib,
  stdenv,
  fetchFromGitHub,
  autoconf,
  automake,
  boost,
  zlib,
  libx11,
  libice,
  libsm,
  libpng,
  libjpeg,
  libtiff,
  pkg-config,
  sdl2-compat,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "povray";
  version = "3.8.0-beta.2";

  src = fetchFromGitHub {
    owner = "POV-Ray";
    repo = "povray";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-BsWalXzEnymiRbBfE/gsNyWgAqzbxEzO/EQiJpbwoKs=";
  };

  nativeBuildInputs = [
    automake
    autoconf
    pkg-config
  ];

  buildInputs = [
    boost
    libx11
    libice
    libsm
    libpng
    libjpeg
    libtiff
    sdl2-compat
    zlib
  ];

  # the installPhase wants to put files into $HOME. I let it put the files
  # to $TMPDIR, so they don't get into the $out
  postPatch = ''
    cd unix
    ./prebuild.sh
    cd ..
    export HOME=$TMPDIR
    sed -i -e 's/^povconfuser.*/povconfuser=$(TMPDIR)\/povray/' Makefile.{am,in}
    sed -i -e 's/^povuser.*/povuser=$(TMPDIR)\/.povray/' Makefile.{am,in}
  '';

  # https://github.com/POV-Ray/povray/issues/460
  env.NIX_CFLAGS_COMPILE = toString [
    "-fno-finite-math-only"
    "-DBOOST_BIND_GLOBAL_PLACEHOLDERS"
  ];

  configureFlags = [
    "COMPILED_BY=NixOS"
    "--with-boost-thread=boost_thread"
    "--with-x"
  ];

  preInstall = ''
    mkdir "$TMP/bin"
    for i in chown chgrp; do
      echo '#!${stdenv.shell}' >> "$TMP/bin/$i"
      chmod +x "$TMP/bin/$i"
      PATH="$TMP/bin:$PATH"
    done
  '';

  passthru.ekapkgs-update.version-regex = "^v([0-9]+\\.[0-9]+\\.[0-9]+(-beta\\.[0-9]+)?)$";
  passthru.ekapkgs-update.include-prereleases = true;

  meta = {
    homepage = "http://www.povray.org/";
    description = "Persistence of Vision Raytracer";
    license = lib.licenses.free;
    platforms = lib.platforms.linux;
    mainProgram = "povray";
  };
})
