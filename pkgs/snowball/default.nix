{
  lib,
  stdenv,
  fetchFromGitHub,
  perl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "snowball";
  version = "3.2.1";

  src = fetchFromGitHub {
    owner = "snowballstem";
    repo = "snowball";
    tag = "v${finalAttrs.version}";
    hash = "sha256-duPM6N+wnglL41dp+ZkuAfAjcNPlTWbMZGQm3xHTIL4=";
  };

  nativeBuildInputs = [ perl ];

  preBuild = ''
    chmod +x libstemmer/mkalgorithms.pl libstemmer/mkmodules.pl
    patchShebangs .
  '';

  # Upstream's GNUmakefile has no install target
  installPhase = ''
    runHook preInstall

    install -Dm755 snowball stemwords -t $out/bin
    install -Dm644 libstemmer.a -t $out/lib
    install -Dm644 include/libstemmer.h -t $out/include

    runHook postInstall
  '';

  meta = {
    description = "Snowball stemming language and C/Java library";
    homepage = "https://snowballstem.org/";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
  };
})
