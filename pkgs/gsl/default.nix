{
  fetchurl,
  lib,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "gsl";
  version = "2.9";

  outputs = [
    "out"
    "dev"
  ];

  src = fetchurl {
    url = "mirror://gnu/gsl/gsl-${finalAttrs.version}.tar.gz";
    hash = "sha256-mvdM2fLd6C8265urErbFbkCPL2NfVuCxF8spum3Rsx4=";
  };

  postInstall = ''
    moveToOutput bin/gsl-config "$dev"
  '';

  env.NIX_CFLAGS_COMPILE = lib.optionalString stdenv.hostPlatform.isx86_64 "-mno-fma";

  meta = {
    description = "GNU Scientific Library, a large numerical library";
    homepage = "https://www.gnu.org/software/gsl/";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.all;
  };
})
