{
  lib,
  stdenv,
  fetchFromGitHub,
  asio,
  boost,
  check,
  openssl,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mariadb-galera";
  version = "26.4.29";

  src = fetchFromGitHub {
    owner = "mariadb-corporation";
    repo = "galera";
    tag = "release_${finalAttrs.version}";
    hash = "sha256-S9aLFGtZ3zKHbxWFK9BtCGjY9pscZqzFHS/tCIStevU=";
    fetchSubmodules = true;
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  buildInputs = [
    asio
    boost.dev
    check
    openssl
  ];

  preConfigure = ''
    rm -r asio/{asio,asio.hpp}
  '';

  postInstall = ''
    mkdir $out/lib/galera
    ln -s $out/lib/libgalera_smm.so $out/lib/galera/libgalera_smm.so
  '';

  meta = {
    description = "Galera 3 wsrep provider library";
    mainProgram = "garbd";
    homepage = "https://galeracluster.com/";
    license = lib.licenses.lgpl2Only;
    platforms = lib.platforms.linux;
  };
})
