{
  lib,
  stdenv,
  buildPackages,
  fetchFromGitHub,
  pkg-config,
  python3,
  ncurses,
  sqlite,
  zlib,
  lua,
  perl,
  which,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "stone-soup";
  version = "0.35.0";

  src = fetchFromGitHub {
    owner = "crawl";
    repo = "crawl";
    tag = "${finalAttrs.version}";
    hash = "sha256-eo3NwEHf7hY18C43rDeXXssJ32KXA/1mr60zRD+1/Ig=";
    fetchSubmodules = true;
  };

  strictDeps = true;

  nativeBuildInputs = [
    perl
    pkg-config
    (python3.withPackages (ps: [
      ps.pyyaml
      ps.setuptools
    ]))
    which
  ];

  buildInputs = [
    ncurses
    sqlite
    zlib
    lua.v5_4
  ];

  preBuild = ''
    cd crawl-ref/source
    # upstream normally derives the version from the VCS checkout
    echo "${finalAttrs.version}" > util/release_ver
    patchShebangs util
  '';

  makeFlags = [
    "prefix=$(out)"
    "FORCE_CC=${stdenv.cc.targetPrefix}cc"
    "FORCE_CXX=${stdenv.cc.targetPrefix}c++"
    "HOSTCXX=${buildPackages.stdenv.cc.targetPrefix}c++"
    "DATADIR=$(out)/share/crawl"
    "SAVEDIR=~/.crawl"
    "NO_PKGCONFIG="
    "BUILD_PCRE="
    "LUA_PACKAGE=lua5.4"
  ];

  buildFlags = [ "install" ];

  dontInstall = true;

  meta = {
    description = "Dungeon Crawl Stone Soup roguelike game";
    homepage = "https://crawl.develz.org/";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.unix;
    mainProgram = "crawl";
  };
})
