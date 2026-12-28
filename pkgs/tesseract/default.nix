{
  lib,
  callPackage,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  curl,
  leptonica,
  libarchive,
  libpng,
  libtiff,
  icu,
  pango,
  # Default to the existing engine without models. Pass a list of language
  # codes for the CLI, or null to explicitly request all available models.
  enableLanguages ? [ ],
}:

let
  base = stdenv.mkDerivation (finalAttrs: {
    pname = "tesseract";
    version = "5.5.6";

    src = fetchFromGitHub {
      owner = "tesseract-ocr";
      repo = "tesseract";
      tag = finalAttrs.version;
      sha256 = "sha256-jMbzRfkkPXosa1uw4HPhEIpJ8MG/BB/lGYtrDwwdpPs=";
    };

    nativeBuildInputs = [
      pkg-config
      autoreconfHook
    ];

    buildInputs = [
      curl
      leptonica
      libarchive
      libpng
      libtiff
      icu
      pango
    ];

    passthru.tests = lib.optionalAttrs (!stdenv.isCross) {
      languages = callPackage ./test-languages.nix { };
    };

    meta = {
      description = "OCR engine";
      homepage = "https://github.com/tesseract-ocr/tesseract";
      license = lib.licenses.asl20;
      platforms = lib.platforms.unix;
      mainProgram = "tesseract";
    };
  });
in
if enableLanguages == [ ] then
  base
else
  callPackage ./languages.nix { inherit base enableLanguages; }
