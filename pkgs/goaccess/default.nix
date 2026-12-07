{
  lib,
  stdenv,
  autoreconfHook,
  fetchFromGitHub,
  gettext ? null,
  libmaxminddb,
  ncurses,
  openssl,
  withGeolocation ? true,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "goaccess";
  version = "1.13.1";

  src = fetchFromGitHub {
    owner = "allinurl";
    repo = "goaccess";
    tag = "v${finalAttrs.version}";
    hash = "sha256-s88zi/HFc25dXXP9zcX+jE4PRlS+L0clpyT+2o3zh7I=";
  };

  nativeBuildInputs = [ autoreconfHook ];

  buildInputs = [
    ncurses
    openssl
  ]
  ++ lib.optionals withGeolocation [ libmaxminddb ];

  configureFlags = [
    "--enable-utf8"
    "--with-openssl"
  ]
  ++ lib.optionals withGeolocation [ "--enable-geoip=mmdb" ];

  meta = {
    description = "Real-time web log analyzer and interactive viewer that runs in a terminal in *nix systems";
    homepage = "https://goaccess.io";
    changelog = "https://github.com/allinurl/goaccess/raw/v${finalAttrs.version}/ChangeLog";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "goaccess";
  };
})
