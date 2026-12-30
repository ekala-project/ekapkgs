{
  lib,
  stdenv,
  fetchzip,
  cmake,
}:

stdenv.mkDerivation rec {
  pname = "olm";
  version = "3.2.16";

  # gitlab.matrix.org rejects automated downloads (403); Fedora's lookaside
  # cache holds the identical upstream archive.
  src = fetchzip {
    urls = [
      "https://gitlab.matrix.org/matrix-org/olm/-/archive/${version}/olm-${version}.tar.bz2"
      "https://src.fedoraproject.org/repo/pkgs/libolm/olm-${version}.tar.bz2/sha512/504ddc91297e7aef99e9b25f73b33bac29716ca33eb333bf1217b719d8862438e2cdaadd88cef3dc84e9f618bcc9eeeaf7e513f2d6909cc4a3d98a5dd79b0581/olm-${version}.tar.bz2"
    ];
    hash = "sha256-JX20mpuLO+UoNc8iQlXEHAbH9sfblkBbM1gE27Ve0ac=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  doCheck = true;

  postPatch = ''
    substituteInPlace olm.pc.in \
      --replace '$'{exec_prefix}/@CMAKE_INSTALL_LIBDIR@ @CMAKE_INSTALL_FULL_LIBDIR@ \
      --replace '$'{prefix}/@CMAKE_INSTALL_INCLUDEDIR@ @CMAKE_INSTALL_FULL_INCLUDEDIR@

    substituteInPlace CMakeLists.txt \
      --replace-fail \
        'cmake_minimum_required(VERSION 3.4)' \
        'cmake_minimum_required(VERSION 3.10)'
  ''
  + lib.optionalString (stdenv.cc.isClang && lib.versionAtLeast stdenv.cc.version "19") ''
    substituteInPlace include/olm/list.hh \
      --replace-fail "T * const other_pos = other._data;" "T const * other_pos = other._data;"
  '';

  meta = {
    description = "Implements double cryptographic ratchet and Megolm ratchet";
    homepage = "https://gitlab.matrix.org/matrix-org/olm";
    license = lib.licenses.asl20;
  };
}
