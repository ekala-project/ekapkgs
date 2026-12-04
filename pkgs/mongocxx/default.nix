{
  lib,
  stdenv,
  fetchFromGitHub,
  mongoc,
  openssl,
  cyrus_sasl,
  cmake,
  validatePkgConfig,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mongocxx";
  version = "4.6.2-1";

  src = fetchFromGitHub {
    owner = "mongodb";
    repo = "mongo-cxx-driver";
    tag = "debian/${finalAttrs.version}";
    hash = "sha256-5pXwhccqBtnPkGc4Q2AOn/SwohYSPgruDwM1yo+qkeA=";
  };

  postPatch = ''
    substituteInPlace src/bsoncxx/cmake/libbsoncxx.pc.in \
      src/mongocxx/cmake/libmongocxx.pc.in \
      --replace "\''${prefix}/" ""
  '';

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    validatePkgConfig
  ];

  buildInputs = [
    mongoc
    openssl
    cyrus_sasl
  ];

  cmakeEntries = {
    CMAKE_CXX_STANDARD = "20";
    BUILD_VERSION = "${finalAttrs.version}";
    ENABLE_UNINSTALL = false;
  };

  passthru.tests.pkg-config = testers.testMetaPkgConfig finalAttrs.finalPackage;

  meta = {
    description = "Official C++ client library for MongoDB";
    homepage = "http://mongocxx.org";
    license = lib.licenses.asl20;
    pkgConfigModules = [
      "libmongocxx"
      "libbsoncxx"
    ];
    platforms = lib.platforms.all;
  };
})
