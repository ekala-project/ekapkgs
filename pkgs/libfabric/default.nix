{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  autoreconfHook,
  libuuid,
  numactl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libfabric";
  version = "2.8.0";

  src = fetchFromGitHub {
    owner = "ofiwg";
    repo = "libfabric";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-+o0dR3edLv73DZmYeuYdfgmMslhvXw4MQsao4vzEKPE=";
  };

  outputs = [
    "out"
    "dev"
    "man"
  ];

  nativeBuildInputs = [
    pkg-config
    autoreconfHook
  ];

  buildInputs = [
    libuuid
    numactl
  ];

  configureFlags = [
    "--disable-psm2"
    "--enable-opx"
  ];

  meta = {
    homepage = "https://ofiwg.github.io/libfabric/";
    description = "Open Fabric Interfaces";
    license = with lib.licenses; [
      gpl2
      bsd2
    ];
    platforms = lib.platforms.all;
  };
})
