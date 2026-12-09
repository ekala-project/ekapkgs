{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  doxygen,
  zlib,
  stb,
  tbb,
  rply,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "geogram";
  version = "1.10.2";

  src = fetchFromGitHub {
    owner = "BrunoLevy";
    repo = "geogram";
    tag = "v${finalAttrs.version}";
    hash = "sha256-JLTdU4W5w4pW/a6/mo2G+aRdpq0C5iSy4xYgTmsRDYw=";
    fetchSubmodules = true;
  };

  outputs = [
    "lib"
    "dev"
    "doc"
    "out"
  ];

  strictDeps = true;

  cmakeEntries = {
    GEOGRAM_WITH_TRIANGLE = false;
    GEOGRAM_WITH_LEGACY_NUMERICS = false;
    GEOGRAM_WITH_LUA = false;
    GEOGRAM_WITH_GRAPHICS = false;
    GEOGRAM_FOR_DEBIAN = true;
    GEOGRAM_LIB_ONLY = true;
  };

  cmakeFlags = [
    (lib.cmakeOptionType "path" "GEOGRAM_INSTALL_CMAKE_DIR" "${placeholder "dev"}/lib/cmake")
    (lib.cmakeOptionType "path" "GEOGRAM_INSTALL_PKGCONFIG_DIR" "${placeholder "dev"}/lib/pkgconfig")
  ];

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    doxygen
  ];

  buildInputs = [
    zlib
    stb
    tbb
    rply
  ];

  patches = [
    ./replace-bundled-zlib.patch
    # Use the bundled libMeshb 7 (libmeshb in this repo is 8.x with a new API)
    # and only link optional deps when enabled
    ./cmake-fix-link-libraries.patch
  ];

  postBuild = ''
    make doc-devkit-full
  '';

  meta = {
    description = "Programming Library with Geometric Algorithms";
    longDescription = ''
      Geogram contains the main results in Geometry Processing from the former ALICE Inria project,
      that is, more than 30 research articles published in ACM SIGGRAPH, ACM Transactions on Graphics,
      Symposium on Geometry Processing and Eurographics.
    '';
    homepage = "https://github.com/BrunoLevy/geogram";
    license = lib.licenses.bsd3;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  };
})
