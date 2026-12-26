{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "nerd-fonts-meslo-lg";
  version = "3.5.1";

  src = fetchurl {
    url = "https://github.com/ryanoasis/nerd-fonts/releases/download/v${finalAttrs.version}/Meslo.tar.xz";
    hash = "sha256-a2YkYy3Ghz37doHD+BjnwBq2AatwdpC2RAkzu+V+KxE=";
  };

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    dst_opentype=$out/share/fonts/opentype/NerdFonts/Meslo
    dst_truetype=$out/share/fonts/truetype/NerdFonts/Meslo

    find -name \*.otf -exec mkdir -p $dst_opentype \; -exec cp -p {} $dst_opentype \;
    find -name \*.ttf -exec mkdir -p $dst_truetype \; -exec cp -p {} $dst_truetype \;

    runHook postInstall
  '';

  meta = {
    description = "Nerd Fonts: Meslo LG with Nerd Font glyphs";
    license = with lib.licenses; [
      asl20
      mit
    ];
    homepage = "https://nerdfonts.com/";
    changelog = "https://github.com/ryanoasis/nerd-fonts/blob/v${finalAttrs.version}/changelog.md";
    platforms = lib.platforms.all;
  };
})
