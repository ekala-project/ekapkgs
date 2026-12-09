{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  gettext,
  libmaxminddb,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "subnetcalc";
  version = "3.0.1";

  src = fetchFromGitHub {
    owner = "dreibh";
    repo = "subnetcalc";
    tag = "subnetcalc-${finalAttrs.version}";
    hash = "sha256-2QBGNk+bQd29sKPhn3yPJv3w71+V1bjjRJsqPRf0YwA=";
  };

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    ninja
    gettext
  ];

  buildInputs = [
    libmaxminddb
  ];

  meta = {
    description = "IPv4/IPv6 subnet address calculator";
    homepage = "https://www.uni-due.de/~be0001/subnetcalc/";
    license = lib.licenses.gpl3Plus;
    longDescription = ''
      SubNetCalc is an IPv4/IPv6 subnet address calculator. For given IPv4 or
      IPv6 address and netmask or prefix length, it calculates network address,
      broadcast address, maximum number of hosts and host address range. Also,
      it prints the addresses in binary format for better understandability.
      Furthermore, it prints useful information on specific address types (e.g.
      type, scope, interface ID, etc.).
    '';
    mainProgram = "subnetcalc";
    platforms = lib.platforms.unix;
  };
})
