{
  lib,
  cmake,
  fetchFromGitHub,
  stdenv,
  zint,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "zxing-cpp";
  version = "3.2.1";

  src = fetchFromGitHub {
    owner = "zxing-cpp";
    repo = "zxing-cpp";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sgIQyoME5w6l6T7SupGdkqhlrSLuGAzeRHTRbKnafqA=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  buildInputs = [ zint ];

  cmakeEntries = {
    ZXING_BLACKBOX_TESTS = false;
    ZXING_DEPENDENCIES = "LOCAL";
    ZXING_EXAMPLES = false;
    ZXING_USE_BUNDLED_ZINT = false;
    # Keep the old (pre-3.0 default) writer API available alongside the new zint-based one
    ZXING_WRITERS = "BOTH";
  };

  meta = {
    homepage = "https://github.com/zxing-cpp/zxing-cpp";
    changelog = "https://github.com/zxing-cpp/zxing-cpp/releases/tag/${finalAttrs.src.rev}";
    description = "C++ port of zxing (a Java barcode image processing library)";
    longDescription = ''
      ZXing-C++ ("zebra crossing") is an open-source, multi-format 1D/2D barcode
      image processing library implemented in C++.

      It was originally ported from the Java ZXing Library but has been
      developed further and now includes many improvements in terms of quality
      and performance. It can both read and write barcodes in a number of
      formats.
    '';
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
  };
})
