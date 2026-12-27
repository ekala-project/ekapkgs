{
  lib,
  stdenvNoCC,
  fetchurl,
  installFonts,
}:

{
  pname,
  version,
  family,
  hash,
  license,
}:

let
  archive = lib.replaceStrings [ " " ] [ "" ] family;
in
stdenvNoCC.mkDerivation (finalAttrs: {
  inherit pname version;

  src = fetchurl {
    url = "https://github.com/ryanoasis/nerd-fonts/releases/download/v${finalAttrs.version}/${archive}.tar.xz";
    inherit hash;
  };

  sourceRoot = ".";

  nativeBuildInputs = [ installFonts ];

  dontInstallFonts = true;

  installPhase = ''
    runHook preInstall

    installFont otf "$out/share/fonts/opentype/NerdFonts/${archive}"
    installFont ttf "$out/share/fonts/truetype/NerdFonts/${archive}"
    test -d "$out/share/fonts"

    shopt -s nullglob
    install -Dm644 -t "$out/share/doc/${finalAttrs.pname}" LICEN[CS]E* OFL*

    runHook postInstall
  '';

  passthru.ekapkgs-update.github-repo = "ryanoasis/nerd-fonts";

  meta = {
    description = "${family} with Nerd Font glyphs";
    license = [
      license
      lib.licenses.mit
    ];
    homepage = "https://www.nerdfonts.com/";
    changelog = "https://github.com/ryanoasis/nerd-fonts/blob/v${finalAttrs.version}/changelog.md";
    platforms = lib.platforms.all;
  };
})
