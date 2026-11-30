{
  lib,
  stdenv,
  fetchFromGitHub,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mxml";
  version = "4.0.7";

  src = fetchFromGitHub {
    owner = "michaelrsweet";
    repo = "mxml";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-sCPuNguH0IFq63JKyFqzAzMo1ZHE2HPQ+tlKY5/KnJk=";
  };

  configureFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    "--with-archflags=\"-mmacosx-version-min=10.14\""
  ];

  meta = {
    description = "Small XML library";
    homepage = "https://www.msweet.org/mxml/";
    license = lib.licenses.asl20;
    platforms = lib.platforms.all;
  };
})
