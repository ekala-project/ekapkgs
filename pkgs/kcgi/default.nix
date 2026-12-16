{
  lib,
  stdenv,
  bmake,
  pkg-config,
  fetchFromGitHub,
  libbsd,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "kcgi";
  version = "1.0.1";

  src = fetchFromGitHub {
    owner = "kristapsdz";
    repo = "kcgi";
    tag = "VERSION_${lib.replaceStrings [ "." ] [ "_" ] finalAttrs.version}";
    hash = "sha256-XFcag1oRsw+Qu9tjJvRcg2gAg0E0wh3poI/2mksSok4=";
  };

  patchPhase = ''
    substituteInPlace configure \
      --replace /usr/local /
  '';

  # Upstream Makefile requires BSD make
  nativeBuildInputs = [
    bmake
    pkg-config
  ];

  buildInputs = [ zlib ] ++ lib.optionals stdenv.hostPlatform.isLinux [ libbsd ];

  dontAddPrefix = true;

  installFlags = [ "DESTDIR=$(out)" ];

  meta = {
    broken = (stdenv.hostPlatform.isLinux && stdenv.hostPlatform.isAarch64);
    homepage = "https://kristaps.bsd.lv/kcgi";
    description = "Minimal CGI and FastCGI library for C/C++";
    license = lib.licenses.isc;
    platforms = lib.platforms.all;
    mainProgram = "kfcgi";
  };
})
