{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "nerd-fonts-bitstream-vera-sans-mono";
  version = "3.5.1";

  src = fetchurl {
    url = "https://github.com/ryanoasis/nerd-fonts/releases/download/v${finalAttrs.version}/BitstreamVeraSansMono.tar.xz";
    hash = "sha256-pIJ9qqJL4tj3gxtaZbST+j7I4ekqUHYQTYN3+U8bOto=";
  };

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    dst_opentype=$out/share/fonts/opentype/NerdFonts/BitstreamVeraSansMono
    dst_truetype=$out/share/fonts/truetype/NerdFonts/BitstreamVeraSansMono

    find -name \*.otf -exec mkdir -p $dst_opentype \; -exec cp -p {} $dst_opentype \;
    find -name \*.ttf -exec mkdir -p $dst_truetype \; -exec cp -p {} $dst_truetype \;

    runHook postInstall
  '';

  meta = {
    description = "Nerd Fonts: Bitstream Vera Sans Mono with Nerd Font glyphs";
    license = with lib.licenses; [
      bitstreamVera
      mit
    ];
    homepage = "https://nerdfonts.com/";
    changelog = "https://github.com/ryanoasis/nerd-fonts/blob/v${finalAttrs.version}/changelog.md";
    platforms = lib.platforms.all;
  };
})
