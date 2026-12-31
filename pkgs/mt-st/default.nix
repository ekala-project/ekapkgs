{
  lib,
  stdenv,
  fetchFromGitHub,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "mt-st";
  version = "1.11";

  src = fetchFromGitHub {
    owner = "iustin";
    repo = "mt-st";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ymXNqoZfPq7g5QeH7ENO0lu4mc7CyxvUFNH6cRU8tW8=";
  };

  installFlags = [
    "PREFIX="
    "DESTDIR=$(out)"
    "COMPLETIONINSTALLDIR=$(out)/share/bash-completion/completions"
  ];

  meta = {
    description = "Magnetic Tape control tools for Linux";
    longDescription = ''
      Fork of the standard "mt" tool with additional Linux-specific IOCTLs.
    '';
    homepage = "https://github.com/iustin/mt-st";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
  };
})
