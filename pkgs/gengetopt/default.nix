{
  fetchurl,
  lib,
  stdenv,
  texinfo,
  help2man,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gengetopt";
  version = "2.23.1";

  src = fetchurl {
    url = "mirror://gnu/gengetopt/gengetopt-${finalAttrs.version}.tar.xz";
    sha256 = "sha256-O53vSEIr1F94r5WTYgC3+ShzaaPbdsSQfEL+EPSSKrY=";
  };

  doCheck = true;

  enableParallelBuilding = false;

  nativeBuildInputs = [
    texinfo
    help2man
  ];

  # glibc 2.44 defines bsearch, strchr, memchr, ... as function-like _Generic
  # macros, which expand inside the bundled gnulib's ISO C N3322
  # redeclarations (they only add nonnull attributes), so drop those blocks
  postPatch = ''
    substituteInPlace configure --replace \
      'set -o posix' \
      'set +o posix'
    substituteInPlace gl/stdlib.in.h gl/string.in.h \
      --replace-fail \
        '#if defined __GNUC__ && __GNUC__ >= 15 && !defined __clang__' \
        '#if 0'
  '';

  env = lib.optionalAttrs stdenv.cc.isClang {
    CXXFLAGS = "-std=c++14";
  };

  meta = {
    description = "Command-line option parser generator";
    mainProgram = "gengetopt";
    homepage = "https://www.gnu.org/software/gengetopt/";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.all;
  };
})
