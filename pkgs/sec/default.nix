{
  fetchFromGitHub,
  perl,
  lib,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sec";
  version = "2.9.5";

  src = fetchFromGitHub {
    owner = "simple-evcorr";
    repo = "sec";
    tag = finalAttrs.version;
    sha256 = "sha256-16H8J1psiZLn7tLpyr/w/xS7FgoLNV+FqF8Dcyy/P2w=";
  };

  buildInputs = [ perl ];

  dontBuild = false;

  installPhase = ''
    mkdir -p $out/bin $out/share/man/man1
    cp sec $out/bin
    cp sec.man $out/share/man/man1/sec.1
  '';

  meta = {
    homepage = "https://simple-evcorr.github.io";
    license = lib.licenses.gpl2Plus;
    description = "Simple Event Correlator";
    platforms = lib.platforms.all;
    mainProgram = "sec";
  };
})
