{
  lib,
  stdenv,
  fetchFromGitHub,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "can-utils";
  version = "2027.01";

  src = fetchFromGitHub {
    owner = "linux-can";
    repo = "can-utils";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dXQ147m8JRX0z4JT537K7AmT9KQOE4OjJ0wwhYcgPzY=";
  };

  makeFlags = [ "PREFIX=$(out)" ];

  meta = {
    description = "CAN userspace utilities and tools (for use with Linux SocketCAN)";
    homepage = "https://github.com/linux-can/can-utils";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
  };
})
