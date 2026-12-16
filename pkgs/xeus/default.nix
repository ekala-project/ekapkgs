{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  doctest,
  nlohmann_json,
  libuuid,
  xtl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xeus";
  version = "6.2.1";

  src = fetchFromGitHub {
    owner = "jupyter-xeus";
    repo = "xeus";
    tag = finalAttrs.version;
    hash = "sha256-fggk6FakrUSdPQrkSed8iOb5PLUJleWhqrnzeF0q41s=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  buildInputs = [
    doctest
    nlohmann_json
    libuuid
  ];

  cmakeEntries = {
    XEUS_BUILD_TESTS = true;
  };

  doCheck = true;

  preCheck = "export LD_LIBRARY_PATH=$PWD";

  meta = {
    homepage = "https://xeus.readthedocs.io";
    description = "C++ implementation of the Jupyter Kernel protocol";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.all;
  };
})
