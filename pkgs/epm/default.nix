{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  rpm,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "epm";
  version = "5.1.1";

  src = fetchFromGitHub {
    owner = "jimjag";
    repo = "epm";
    rev = "v${finalAttrs.version}";
    hash = "sha256-MLpml8VfuPdLRfUsUnfGlVj7eKxz+iCcIeww1flQnMo=";
  };

  buildInputs = [ rpm ];

  meta = {
    description = "ESP Package Manager generates distribution archives for a variety of platforms";
    homepage = "https://jimjag.github.io/epm/";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
  };
})
