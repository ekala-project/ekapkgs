{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "nerd-fonts-victor-mono";
  version = "3.5.1";

  src = fetchurl {
    url = "https://github.com/ryanoasis/nerd-fonts/releases/download/v${finalAttrs.version}/VictorMono.tar.xz";
    hash = "sha256-xsUmV5IYNYYjFLftu8z1aVFGwebF01B8Peq4jlVSFe0=";
  };

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    dst_opentype=$out/share/fonts/opentype/NerdFonts/VictorMono
    dst_truetype=$out/share/fonts/truetype/NerdFonts/VictorMono

    find -name \*.otf -exec mkdir -p $dst_opentype \; -exec cp -p {} $dst_opentype \;
    find -name \*.ttf -exec mkdir -p $dst_truetype \; -exec cp -p {} $dst_truetype \;

    runHook postInstall
  '';

  meta = {
    description = "Nerd Fonts: Victor Mono with Nerd Font glyphs";
    license = with lib.licenses; [
      mit
    ];
    homepage = "https://nerdfonts.com/";
    changelog = "https://github.com/ryanoasis/nerd-fonts/blob/v${finalAttrs.version}/changelog.md";
    platforms = lib.platforms.all;
  };
})
