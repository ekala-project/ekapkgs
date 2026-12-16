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
  version = "4.6.2";

  src = fetchFromGitHub {
    owner = "mongodb";
    repo = "mongo-cxx-driver";
    tag = "r${finalAttrs.version}";
    hash = "sha256-5YJdLhgy1TBRW7cNOXgwJeOHQfhTtTCfJXqEQREb6sI=";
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

  # Only track rX.Y.Z release tags (not packaging tags like 4.6.2-1)
  passthru.ekapkgs-update.version-regex = "^r([0-9]+\\.[0-9]+\\.[0-9]+)$";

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
