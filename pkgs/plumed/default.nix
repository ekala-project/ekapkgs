{
  stdenv,
  lib,
  fetchFromGitHub,
  blas,
}:

assert !blas.isILP64;

stdenv.mkDerivation (finalAttrs: {
  pname = "plumed";
  version = "2.10.3";

  src = fetchFromGitHub {
    owner = "plumed";
    repo = "plumed2";
    tag = "v${finalAttrs.version}";
    hash = "sha256-v8bKkIwOXSezaBlkmNuYXMvAMQRynXWXuyCfFsiEogE=";
  };

  postPatch = ''
    patchShebangs .
  '';

  buildInputs = [ blas ];

  passthru.ekapkgs-update.version-regex = "^v([0-9]+\\.[0-9]+\\.[0-9]+)$";

  meta = {
    description = "Molecular metadynamics library";
    homepage = "https://github.com/plumed/plumed2";
    license = lib.licenses.lgpl3Only;
  };
})
