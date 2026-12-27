{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "nerd-fonts-symbols-only";
  version = "3.5.1";

  src = fetchurl {
    url = "https://github.com/ryanoasis/nerd-fonts/releases/download/v${finalAttrs.version}/NerdFontsSymbolsOnly.tar.xz";
    hash = "sha256-ARcvN9uFQ+2xAuXLXGQQHJ9GhmMIBNSbQZqgeyOmmZY=";
  };

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    dst_opentype=$out/share/fonts/opentype/NerdFonts/Symbols
    dst_truetype=$out/share/fonts/truetype/NerdFonts/Symbols

    find -name \*.otf -exec mkdir -p $dst_opentype \; -exec cp -p {} $dst_opentype \;
    find -name \*.ttf -exec mkdir -p $dst_truetype \; -exec cp -p {} $dst_truetype \;

    runHook postInstall
  '';

  meta = {
    description = "Nerd Fonts: Symbols Only (iconic font glyphs)";
    license = lib.licenses.mit;
    homepage = "https://nerdfonts.com/";
    changelog = "https://github.com/ryanoasis/nerd-fonts/blob/v${finalAttrs.version}/changelog.md";
    platforms = lib.platforms.all;
  };
})
