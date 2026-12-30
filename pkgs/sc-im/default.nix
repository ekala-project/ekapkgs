{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  pkg-config,
  which,
  bison,
  gnuplot,
  libxml2,
  libzip,
  ncurses,
}:

stdenv.mkDerivation rec {
  pname = "sc-im";
  version = "0.8.6";

  src = fetchFromGitHub {
    owner = "andmarti1424";
    repo = "sc-im";
    tag = "v${version}";
    sha256 = "sha256-mFJV5iUGM+6FJQ3YS8mpOEb7r5w6lNQ+zUH+J45Tc3s=";
  };

  sourceRoot = "${src.name}/src";

  nativeBuildInputs = [
    makeWrapper
    pkg-config
    which
    bison
  ];

  buildInputs = [
    gnuplot
    libxml2
    libzip
    ncurses
  ];

  makeFlags = [ "prefix=${placeholder "out"}" ];

  # https://github.com/andmarti1424/sc-im/issues/884
  hardeningDisable = [ "fortify" ];

  env.NIX_CFLAGS_COMPILE = lib.optionalString stdenv.cc.isClang "-Wno-error=implicit-function-declaration";

  postInstall = ''
    wrapProgram "$out/bin/sc-im" --prefix PATH : "${lib.makeBinPath [ gnuplot ]}"
  '';

  meta = {
    changelog = "https://github.com/andmarti1424/sc-im/blob/${src.rev}/CHANGES";
    homepage = "https://github.com/andmarti1424/sc-im";
    description = "Ncurses spreadsheet program for terminal";
    license = lib.licenses.bsdOriginal;
    mainProgram = "sc-im";
  };
}
