{
  lib,
  stdenv,
  autoreconfHook,
  makeWrapper,
  fetchFromGitHub,
  ncurses,
  parted,
  pkg-config,
  libconfig,
  libnvme,
  hdparm,
  smartmontools,
  dmidecode,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "nwipe";
  version = "0.43.2";

  src = fetchFromGitHub {
    owner = "martijnvanbrummelen";
    repo = "nwipe";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-m4miq/oSgXY1kVxYOPVDs50SQ3izIDopOQ/XhIWbQu4=";
  };

  nativeBuildInputs = [
    autoreconfHook
    makeWrapper
    pkg-config
  ];

  buildInputs = [
    ncurses
    parted
    libconfig
    libnvme
  ];

  postInstall = ''
    wrapProgram $out/bin/nwipe \
      --prefix PATH : ${
        lib.makeBinPath [
          hdparm
          smartmontools
          dmidecode
        ]
      }
  '';

  meta = {
    description = "Securely erase disks";
    mainProgram = "nwipe";
    homepage = "https://github.com/martijnvanbrummelen/nwipe";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
  };
})
