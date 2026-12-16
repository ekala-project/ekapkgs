{
  lib,
  stdenv,
  fetchFromGitHub,
  zlib,
  blas,
  lapack,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "plink-ng";
  version = "1.9.1";

  src = fetchFromGitHub {
    owner = "chrchang";
    repo = "plink-ng";
    tag = "v${finalAttrs.version}";
    hash = "sha256-noFVk7rjKUS5NHQVmy6NxbSYoCTIiBLcSRMCyT/9s4s=";
  };

  buildInputs = [
    zlib
  ]
  ++ lib.optionals (!stdenv.hostPlatform.isDarwin) [
    blas
    lapack
  ];

  # The repo holds PLINK 1.07, 1.9 and 2.0; this package is PLINK 1.9
  sourceRoot = "${finalAttrs.src.name}/1.9";

  makeFlags = [
    "ZLIB=-lz"
    "BLASFLAGS=-lblas -lcblas -llapack"
  ];

  installPhase = ''
    mkdir -p $out/bin
    cp plink $out/bin
  '';

  # This is PLINK 1.9; the v2.0.0-* tags are the separate PLINK 2 program
  passthru.ekapkgs-update.version-regex = "^v(1\\.[0-9]+\\.[0-9]+)$";

  meta = {
    broken = (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64);
    description = "Comprehensive update to the PLINK association analysis toolset";
    mainProgram = "plink";
    homepage = "https://www.cog-genomics.org/plink2";
    license = lib.licenses.gpl3;
    platforms = lib.platforms.linux;
  };
})
