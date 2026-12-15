{
  stdenv,
  lib,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  jansson,
  openssl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libjwt";
  version = "1.18.4";

  src = fetchFromGitHub {
    owner = "benmcollins";
    repo = "libjwt";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Oy1mSJOQX4aVPp83ScbvB09N3C1ypzryZlPcn0rn2BU=";
  };

  buildInputs = [
    jansson
    openssl
  ];

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  # 2.x/3.x rewrote the API; dependents (slurm) use the 1.x API
  passthru.ekapkgs-update.semver-strategy = "minor";

  meta = {
    homepage = "https://github.com/benmcollins/libjwt";
    description = "JWT C Library";
    license = lib.licenses.mpl20;
    platforms = lib.platforms.all;
  };
})
