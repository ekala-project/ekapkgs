{
  lib,
  stdenv,
  fetchFromGitHub,
  libpcap,
  meson,
  ninja,
  openssl,
  pkg-config,
}:

stdenv.mkDerivation rec {
  pname = "libsrtp";
  version = "2.8.3";

  src = fetchFromGitHub {
    owner = "cisco";
    repo = "libsrtp";
    tag = "v${version}";
    sha256 = "sha256-liSxl0a6MZnJU5qG3SEMoc4OYkxppOw2hGe5VVEHF1M=";
  };

  outputs = [
    "out"
    "dev"
  ];

  nativeBuildInputs = [
    meson
    meson.configurePhaseHook
    ninja
    pkg-config
  ];

  buildInputs = [
    libpcap
    openssl
  ];

  preConfigure = ''
    rm test/rtpw_test.sh \
       test/rtpw_test_gcm.sh
  '';

  mesonEntries = {
    crypto-library = "openssl";
  };

  mesonFeatures = {
    crypto-library-kdf = false;
    doc = false;
    tests = false;
  };

  meta = {
    homepage = "https://github.com/cisco/libsrtp";
    description = "Secure RTP (SRTP) Reference Implementation";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.all;
  };
}
