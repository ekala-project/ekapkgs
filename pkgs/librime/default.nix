{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  boost,
  spdlog,
  leveldb,
  marisa,
  opencc,
  yaml-cpp,
  gtest,
  capnproto,
  pkg-config,
  librime-lua ? null,
  librime-octagram ? null,
  plugins ? lib.filter (p: p != null) [
    librime-lua
    librime-octagram
  ],
}:

let
  copySinglePlugin = plug: "cp -r ${plug} plugins/${plug.name}";
  copyPlugins = ''
    mkdir -p plugins
    ${lib.concatMapStringsSep "\n" copySinglePlugin plugins}
    chmod +w -R plugins/*
  '';
in
stdenv.mkDerivation (finalAttrs: {
  pname = "librime";
  version = "1.18.0";

  src = fetchFromGitHub {
    owner = "rime";
    repo = "librime";
    tag = finalAttrs.version;
    hash = "sha256-rM4uwXxJOnanpvbmcF8Gz/QPFbuiYWxvcsJtDw7drok=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
  ];

  buildInputs = [
    boost
    spdlog
    leveldb
    marisa
    opencc
    yaml-cpp
    gtest
    capnproto
  ]
  ++ plugins;

  # Use the system spdlog instead of the bundled submodule
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail "find_package(Threads)" "find_package(Threads)
    find_package(spdlog REQUIRED)"
  '';

  preConfigure = lib.optionalString (plugins != [ ]) copyPlugins;

  meta = {
    homepage = "https://rime.im/";
    description = "Rime Input Method Engine, the core library";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
  };
})
