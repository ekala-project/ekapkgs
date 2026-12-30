{
  lib,
  stdenv,
  fetchFromGitHub,
  autoreconfHook,
  glib,
  pkg-config,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "meanwhile";
  version = "1.1.1";

  src = fetchFromGitHub {
    owner = "obriencj";
    repo = "meanwhile";
    tag = "v${finalAttrs.version}";
    hash = "sha256-A5857YxRFQt8E045CU6gF4A1fy6J1Npq8KDOGHrdL8w=";
  };

  nativeBuildInputs = [
    autoreconfHook
    pkg-config
  ];

  buildInputs = [ glib ];

  # doxygen docs default to on in the git tree
  configureFlags = [ "--disable-doxygen" ];

  meta = {
    description = "Library for the Lotus Sametime Community Client protocol";
    homepage = "https://sourceforge.net/projects/meanwhile/";
    license = lib.licenses.lgpl21Plus;
    platforms = lib.platforms.unix;
  };
})
