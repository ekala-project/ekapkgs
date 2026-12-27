{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
}:

stdenvNoCC.mkDerivation {
  pname = "ia-writer-duospace";
  version = "0-unstable-2018-10-24";

  # Last change to the Duospace OpenType files before upstream removed them.
  src = fetchFromGitHub {
    owner = "iaolo";
    repo = "iA-Fonts";
    rev = "a97a36f0a194435e2ee0b90d98b1f7ee4e8459ae";
    hash = "sha256-S6Ad41/sB8foogrIxDoWnbEvARttT1syc9xQp5VHL1U=";
  };

  installPhase = ''
    runHook preInstall

    install -Dm644 -t "$out/share/fonts/opentype" "iA Writer Duospace/OTF (Mac)"/*.otf
    install -Dm644 "iA Writer Duospace/LICENSE.md" "$out/share/doc/ia-writer-duospace/LICENSE.md"

    runHook postInstall
  '';

  passthru.ekapkgs-update.skip = true;

  meta = {
    description = "iA Writer Duospace typeface based on IBM Plex Mono";
    homepage = "https://ia.net/topics/in-search-of-the-perfect-writing-font";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
}
