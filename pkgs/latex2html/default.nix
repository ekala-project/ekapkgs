{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  ghostscript,
  netpbm,
  perl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "latex2html";
  version = "2026";

  src = fetchFromGitHub {
    owner = "latex2html";
    repo = "latex2html";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qsCmq4ZMnOIiHBIU3LjbWlAI+hDf2CUhMszXkh2+RhY=";
  };

  buildInputs = [
    ghostscript
    netpbm
    perl
  ];

  # configure looks up perl, gs and the netpbm tools on PATH and embeds their paths
  nativeBuildInputs = [
    makeWrapper
    ghostscript
    netpbm
    perl
  ];

  configurePhase = ''
    runHook preConfigure

    ./configure \
      --prefix="$out" \
      --without-mktexlsr \
      --with-texpath=$out/share/texmf/tex/latex/html

    runHook postConfigure
  '';

  postInstall = ''
    for p in $out/bin/{latex2html,pstoimg}; do \
      wrapProgram $p --add-flags '--tmp="''${TMPDIR:-/tmp}"'
    done
  '';

  meta = {
    description = "LaTeX-to-HTML translator";
    homepage = "https://www.ctan.org/pkg/latex2html";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
