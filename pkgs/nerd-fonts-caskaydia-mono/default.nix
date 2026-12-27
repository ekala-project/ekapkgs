{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "nerd-fonts-caskaydia-mono";
  version = "3.5.1";

  src = fetchurl {
    url = "https://github.com/ryanoasis/nerd-fonts/releases/download/v${finalAttrs.version}/CascadiaMono.tar.xz";
    hash = "sha256-5P4CSLviVY6QfSa1XtKHQDly+UYjmk6j96iv0zZa1ro=";
  };

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    dst_opentype=$out/share/fonts/opentype/NerdFonts/CascadiaMono
    dst_truetype=$out/share/fonts/truetype/NerdFonts/CascadiaMono

    find -name \*.otf -exec mkdir -p $dst_opentype \; -exec cp -p {} $dst_opentype \;
    find -name \*.ttf -exec mkdir -p $dst_truetype \; -exec cp -p {} $dst_truetype \;

    runHook postInstall
  '';

  meta = {
    description = "Nerd Fonts: Cascadia Mono with Nerd Font glyphs";
    license = with lib.licenses; [
      ofl
      mit
    ];
    homepage = "https://nerdfonts.com/";
    changelog = "https://github.com/ryanoasis/nerd-fonts/blob/v${finalAttrs.version}/changelog.md";
    platforms = lib.platforms.all;
  };
})
