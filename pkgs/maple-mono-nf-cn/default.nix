{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "maple-mono-nf-cn";
  version = "7.9";

  src = fetchurl {
    url = "https://github.com/subframe7536/maple-font/releases/download/v${finalAttrs.version}/MapleMono-NF-CN.zip";
    hash = "sha256-r5E7YyKQU0iz9Q5Dl/7cNbOogNte/8znlpADBR3NPpQ=";
  };

  sourceRoot = ".";

  nativeBuildInputs = [ unzip ];

  unpackPhase = ''
    runHook preUnpack
    unzip "$src"
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    dst_truetype=$out/share/fonts/truetype/MapleMono-NF-CN
    mkdir -p "$dst_truetype"
    find . -name '*.ttf' -exec cp -p {} "$dst_truetype/" \;

    runHook postInstall
  '';

  meta = {
    description = "Maple Mono Nerd Font with Chinese glyphs";
    homepage = "https://github.com/subframe7536/maple-font";
    changelog = "https://github.com/subframe7536/maple-font/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
})
