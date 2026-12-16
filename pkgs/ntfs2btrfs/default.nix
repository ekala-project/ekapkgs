{
  lib,
  stdenv,
  fetchFromGitHub,

  cmake,
  ninja,
  pkg-config,

  lzo,
  zlib,
  zstd,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ntfs2btrfs";
  version = "20260810";

  src = fetchFromGitHub {
    owner = "maharmstone";
    repo = "ntfs2btrfs";
    tag = finalAttrs.version;
    hash = "sha256-A+SEfiUsuaOXciBXpDxla7JRf3SU7ywDrPMHPLZrEC4=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    ninja # C++ modules need the Ninja generator
    pkg-config
  ];

  buildInputs = [
    lzo
    zlib
    zstd
  ];

  meta = {
    description = "CLI tool which does in-place conversion of Microsoft's NTFS filesystem to the open-source filesystem Btrfs";
    homepage = "https://github.com/maharmstone/ntfs2btrfs";
    license = lib.licenses.gpl2Only;
    mainProgram = "ntfs2btrfs";
    platforms = lib.platforms.linux;
  };
})
