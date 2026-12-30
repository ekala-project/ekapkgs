{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  pkg-config,
  libplist,
}:

stdenv.mkDerivation rec {
  pname = "libimobiledevice-glue";
  version = "1.4.0";

  src = fetchFromGitHub {
    owner = "libimobiledevice";
    repo = "libimobiledevice-glue";
    tag = version;
    hash = "sha256-qqfzFTMvLr2qv7fFNtvw9oWeRBnC2407nATe0psOA7E=";
  };

  preAutoreconf = ''
    export RELEASE_VERSION=${version}
  '';

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  propagatedBuildInputs = [
    libplist
  ];

  outputs = [
    "out"
    "dev"
  ];

  meta = {
    homepage = "https://github.com/libimobiledevice/libimobiledevice-glue";
    description = "Library with common code used by the libraries and tools around the libimobiledevice project";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.unix;
  };
}
