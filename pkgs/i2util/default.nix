{
  lib,
  stdenv,
  fetchFromGitHub,
  autoconf,
  automake,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "i2util";
  version = "5.2.6";

  src = fetchFromGitHub {
    owner = "perfsonar";
    repo = "i2util";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Xl8Lia6GgglI/IsjiAoMvNMpALGhlZza08LDhaDDC/c=";
  };

  sourceRoot = "${finalAttrs.src.name}/I2util/I2util";

  nativeBuildInputs = [
    autoconf
    automake
  ];

  preConfigure = ''
    ./bootstrap
  '';

  # Only track release tags, not `-bN` betas or packaging tags
  passthru.ekapkgs-update.version-regex = "^v([0-9]+\\.[0-9]+\\.[0-9]+)$";

  meta = {
    description = "Internet2 utility library used by perfSONAR's OWAMP and TWAMP tools";
    homepage = "https://github.com/perfsonar/i2util";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
})
