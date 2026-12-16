{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  json_c,
  libnet,
  libpcap,
  openssl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "ssldump";
  version = "2.0";

  src = fetchFromGitHub {
    owner = "adulau";
    repo = "ssldump";
    rev = "v${finalAttrs.version}";
    hash = "sha256-nxWME/kSYSQakgHteTVypmGHYJa5KU70u8yERNwQkOk=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  buildInputs = [
    json_c
    libnet
    libpcap
    openssl
  ];

  meta = {
    description = "SSLv3/TLS network protocol analyzer";
    homepage = "https://ssldump.sourceforge.net";
    license = with lib.licenses; [
      bsdOriginal
      bsdOriginalShortened
    ];
    platforms = lib.platforms.unix;
    mainProgram = "ssldump";
  };
})
