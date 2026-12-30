{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "bkcrack";
  version = "1.8.3";

  src = fetchFromGitHub {
    owner = "kimci86";
    repo = "bkcrack";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZJ4hon2n62eyPOy95Tl6P+weitph6MR9Eh6ozOufJQw=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  cmakeEntries = {
    BKCRACK_BUILD_TESTING = finalAttrs.finalPackage.doCheck;
  };

  postInstall = ''
    mkdir -p $out/bin $out/share/doc/bkcrack $out/share/licenses/bkcrack
    mv $out/bkcrack $out/bin/
    mv $out/license.txt $out/share/licenses/bkcrack
    mv $out/example $out/tools $out/readme.md $out/share/doc/bkcrack
  '';

  doCheck = true;

  meta = {
    description = "Crack legacy zip encryption with Biham and Kocher's known plaintext attack";
    homepage = "https://github.com/kimci86/bkcrack";
    license = lib.licenses.zlib;
    platforms = lib.platforms.unix;
    mainProgram = "bkcrack";
  };
})
