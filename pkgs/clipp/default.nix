{
  lib,
  stdenv,
  fetchFromGitHub,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "clipp";
  version = "1.5.4";

  src = fetchFromGitHub {
    owner = "muellan";
    repo = "clipp";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-OcIaDMvvSvuGoh6Yno8FV7hKAxuEaAjlmWYuDRHiP0I=";
  };

  installPhase = ''
    mkdir -p $out/share/pkgconfig
    cp -r include $out/
    substitute ${./clipp.pc} $out/share/pkgconfig/clipp.pc \
      --subst-var out \
      --subst-var pname \
      --subst-var version
  '';

  meta = {
    description = "Easy to use, powerful and expressive command line argument handling for C++11/14/17";
    homepage = "https://github.com/muellan/clipp";
    license = lib.licenses.mit;
    platforms = with lib.platforms; all;
  };
})
