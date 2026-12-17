{
  lib,
  stdenv,
  fetchFromGitHub,
  bash,
  cmake,
  pkg-config,
  cfitsio,
  libusb1,
  kmod,
  zlib,
  boost,
  libev,
  libnova,
  curl,
  libjpeg,
  gsl,
  fftw,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "indilib";
  version = "2.2.6.1";

  src = fetchFromGitHub {
    owner = "indilib";
    repo = "indi";
    tag = "v${finalAttrs.version}";
    hash = "sha256-BWD6797ci0HXoNdCFD1IEe+L4cDJt0tA9GBYKdFzNVA=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
  ];

  buildInputs = [
    curl
    cfitsio
    libev
    libusb1
    zlib
    boost
    libnova
    libjpeg
    gsl
    fftw
  ];

  cmakeEntries = {
    # Disables -Werror, which breaks with newer compilers
    FIX_WARNINGS = false;
    CMAKE_INSTALL_LIBDIR = "lib";
    UDEVRULES_INSTALL_DIR = "lib/udev/rules.d";
  };

  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    for f in $out/lib/udev/rules.d/*.rules
    do
      substituteInPlace $f --replace-warn "/bin/sh" "${bash}/bin/sh" \
                           --replace-quiet "/sbin/modprobe" "${kmod}/sbin/modprobe"
    done
  '';

  meta = {
    homepage = "https://www.indilib.org/";
    description = "Implementation of the INDI protocol for POSIX operating systems";
    changelog = "https://github.com/indilib/indi/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.lgpl2Plus;
    platforms = lib.platforms.unix;
  };
})
