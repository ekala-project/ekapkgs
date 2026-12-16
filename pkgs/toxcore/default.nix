{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  libsodium,
  opus,
  libvpx,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "toxcore";
  version = "0.2.25";

  src = fetchFromGitHub {
    owner = "TokTok";
    repo = "c-toxcore";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Tqv1m6BUDx2vMEwGL8JES7XwIlu09fBZnbKhXUIwThA=";
    fetchSubmodules = true;
  };

  postPatch = ''
    substituteInPlace other/pkgconfig/toxcore.pc.in \
      --replace-fail '=''${prefix}/@CMAKE_INSTALL_LIBDIR@' '=@CMAKE_INSTALL_FULL_LIBDIR@' \
      --replace-fail '=''${prefix}/@CMAKE_INSTALL_INCLUDEDIR@' '=@CMAKE_INSTALL_FULL_INCLUDEDIR@'
  '';

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
  ];

  buildInputs = [
    libsodium
    opus
    libvpx
  ];

  cmakeEntries = {
    BOOTSTRAP_DAEMON = false;
  };

  meta = {
    description = "P2P FOSS instant messaging application aimed to replace Skype - core library";
    homepage = "https://tox.chat/";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.unix;
  };
})
