{
  lib,
  stdenv,
  fetchFromGitHub,
  testers,
  autoconf,
  automake,
  check,
  glib,
  libtool,
  openssl,
  pkg-config,
  valgrind,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sofia-sip";
  version = "1.13.20";

  src = fetchFromGitHub {
    owner = "freeswitch";
    repo = "sofia-sip";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xZAj8TAb/klTSVYlJnqOGzpIgsZa+MBQ/MjkyEUUryk=";
  };

  patches = [
    # Disable some failing tests
    # https://github.com/freeswitch/sofia-sip/issues/234
    # run_addrinfo: Fails due to limited networking during build
    # torture_su_root: Aborts with: bit out of range 0 - FD_SETSIZE on fd_set
    # run_check_nta: Times out in client_2_1_1 test, which seems to test some connection protocol fallback thing
    # run_test_nta: "no valid IPv6 addresses available", likely due to no networking in sandbox
    # check_nua, check_sofia, test_nua: Times out no matter how much time is given to it
    ./2001-sofia-sip-Disable-some-tests.patch
  ];

  # This actually breaks these tests, leading to bash trying to execute itself
  # https://github.com/freeswitch/sofia-sip/issues/234
  # Since 1.13.18 nta.c references nua_client_intercept_query_results, so the
  # nta test programs must also link the full library; check_nta and test_nta
  # (disabled above, test_nta links statically) are not built at all
  postPatch = ''
    substituteInPlace libsofia-sip-ua/nta/Makefile.am \
      --replace-fail 'TESTS_ENVIRONMENT =' '#TESTS_ENVIRONMENT =' \
      --replace-fail 'check_PROGRAMS = 	check_nta test_nta_api test_nta portbind' 'check_PROGRAMS = 	test_nta_api portbind' \
      --replace-fail '/s2check/libs2.a -lz' '/s2check/libs2.a ../libsofia-sip-ua.la -lz'
  '';

  strictDeps = true;

  nativeBuildInputs = [
    autoconf
    automake
    libtool
    pkg-config
  ];

  buildInputs = [
    glib
    openssl
  ];

  nativeCheckInputs = [
    valgrind
  ];

  checkInputs = [
    check
    zlib
  ];

  preConfigure = ''
    ./bootstrap.sh
  '';

  configureFlags = [
    (lib.strings.enableFeature true "expensive-checks")
  ];

  # GCC 14+: test_msg.c passes char (*)[8] as char *
  env.NIX_CFLAGS_COMPILE = "-Wno-error=incompatible-pointer-types";

  doCheck = stdenv.buildPlatform.canExecute stdenv.hostPlatform;

  passthru = {
    tests.pkg-config = testers.hasPkgConfigModules {
      package = finalAttrs.finalPackage;
      versionCheck = true;
    };
  };

  meta = {
    description = "Open-source SIP User-Agent library, compliant with the IETF RFC3261 specification";
    homepage = "https://github.com/freeswitch/sofia-sip";
    platforms = lib.platforms.unix;
    license = lib.licenses.lgpl2Plus;
    pkgConfigModules = [
      "sofia-sip-ua"
      "sofia-sip-ua-glib"
    ];
  };
})
