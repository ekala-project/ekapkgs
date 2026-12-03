{
  lib,
  stdenv,
  fetchFromGitHub,
  bison,
  cmake,
  flex,
  pkg-config,
  gnutls,
  libgcrypt,
  libidn,
  lksctp-tools,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "freediameter";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "freeDiameter";
    repo = "freeDiameter";
    rev = "${finalAttrs.version}";
    hash = "sha256-Kz30UZLrvLLIEV64kJTj8PqkmgyvWP0NeE4yJZR4+RA=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    bison
    cmake
    cmake.configurePhaseHook
    flex
    pkg-config
  ];

  buildInputs = [
    gnutls
    libgcrypt
    libidn.v2
    lksctp-tools
  ];

  meta = {
    description = "Implementation of the Diameter Protocol";
    homepage = "https://github.com/freeDiameter/freeDiameter";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
  };
})
