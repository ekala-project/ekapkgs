{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  boost,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "quantlib";
  version = "1.44.1";

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "lballabio";
    repo = "QuantLib";
    tag = "v${finalAttrs.version}";
    hash = "sha256-RfvOrBf3IchAq4ctjHx3+wkxG8Oh1JUfx3OOBumdWMA=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  buildInputs = [ boost ];

  # Required by RQuantLib, may be beneficial for others too
  cmakeEntries = {
    QL_HIGH_RESOLUTION_DATE = true;
  };

  # Needed for RQuantLib and possible others
  postInstall = ''
    cp ./quantlib-config $out/bin/
  '';

  meta = {
    description = "Free/open-source library for quantitative finance";
    homepage = "https://quantlib.org";
    changelog = "https://github.com/lballabio/QuantLib/releases/tag/v${finalAttrs.version}";
    platforms = lib.platforms.unix;
    license = lib.licenses.bsd3;
  };
})
