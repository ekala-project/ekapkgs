{
  lib,
  stdenv,
  fetchFromGitHub,
  apacheHttpd,
  python3,
  ncurses,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mod_wsgi";
  version = "6.1.2";

  src = fetchFromGitHub {
    owner = "GrahamDumpleton";
    repo = "mod_wsgi";
    tag = "mod_wsgi-${finalAttrs.version}";
    hash = "sha256-rWr7wUMO4fMTOE6HrqPvpfBv5wgDA+FZIrLlBgoYVn0=";
  };

  nativeBuildInputs = [
    apacheHttpd.dev
    python3
  ];

  buildInputs = [
    apacheHttpd
    python3
    ncurses
  ];

  postPatch = ''
    substituteInPlace configure --replace-fail '/usr/bin/lipo' 'lipo'
  '';

  makeFlags = [
    "LIBEXECDIR=$(out)/modules"
  ];

  meta = {
    homepage = "https://github.com/GrahamDumpleton/mod_wsgi";
    description = "Host Python applications in Apache through the WSGI interface";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
  };
})
