{
  lib,
  stdenv,
  fetchFromGitHub,
  cairo,
  cmake,
  pkg-config,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "frei0r-plugins";
  version = "3.8.0";

  src = fetchFromGitHub {
    owner = "dyne";
    repo = "frei0r";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5iB5Y8PA70VcXdabyBXu68AeUaEQ/VKqwCQdsDCLdKI=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
  ];

  buildInputs = [
    cairo
  ];

  cmakeEntries = {
    # Defaults to 3.0.0; used for the project and pkg-config version
    FREI0R_VERSION = finalAttrs.version;
    # These plugin groups became required-by-default in 3.x; keep the
    # previous cairo-only plugin set
    WITHOUT_OPENCV = true;
    WITHOUT_GAVL = true;
    WITHOUT_OPENGL = true;
  };

  meta = {
    homepage = "https://frei0r.dyne.org";
    description = "Minimalist, cross-platform, shared video plugins";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.unix;
  };
})
