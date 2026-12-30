{
  lib,
  stdenv,
  fetchFromGitHub,
  ncurses,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gopher";
  version = "4.0.0";

  src = fetchFromGitHub {
    owner = "jgoerzen";
    repo = "gopher";
    tag = "release/${finalAttrs.version}";
    hash = "sha256-Hgo6I7Wz49SKQ1QM3CvpNF+gi+O4XNxi8NHlXlp3d9o=";
  };

  buildInputs = [ ncurses ];

  # C23 (GCC 15 default) rejects K&R empty-parens declarations as no-arg functions
  env.NIX_CFLAGS_COMPILE = "-std=gnu17";

  preConfigure = "export LIBS=-lncurses";

  meta = {
    homepage = "http://gopher.quux.org:70/devel/gopher";
    description = "Ncurses gopher client";
    platforms = lib.platforms.linux; # clang doesn't like local regex.h
    license = lib.licenses.gpl2;
  };
})
