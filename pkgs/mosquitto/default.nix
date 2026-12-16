{
  stdenv,
  lib,
  fetchFromGitHub,
  cmake,
  docbook-xsl,
  libxslt,
  c-ares,
  cjson,
  libargon2,
  libuuid,
  libuv,
  libwebsockets,
  openssl,
  withSystemd ? lib.meta.availableOn stdenv.hostPlatform systemd,
  sqlite,
  systemd,
  uthash,
}:

let
  # Mosquitto needs external poll enabled in libwebsockets.
  libwebsockets' = libwebsockets.overrideAttrs (old: {
    cmakeEntries = old.cmakeEntries // {
      LWS_WITH_EXTERNAL_POLL = true;
      LWS_WITH_HTTP2 = false;
      # HTTP/3 (default since libwebsockets 5.x) forces the GnuTLS backend
      LWS_WITH_HTTP3 = false;
    };
  });

in
stdenv.mkDerivation (finalAttrs: {
  pname = "mosquitto";
  version = "2.1.4";

  src = fetchFromGitHub {
    owner = "eclipse-mosquitto";
    repo = "mosquitto";
    tag = "v${finalAttrs.version}";
    hash = "sha256-uJF9fBmt13crW1SPuT948xGfSQ+SiN8HKB0rQif4ZUw=";
  };

  postPatch = ''
    for f in html manpage ; do
      substituteInPlace man/$f.xsl \
        --replace http://docbook.sourceforge.net/release/xsl/current ${docbook-xsl}/share/xml/docbook-xsl
    done

    for f in libmosquitto.pc.in libmosquittopp.pc.in ; do
      substituteInPlace $f \
        --replace-fail 'includedir=''${prefix}/include' 'includedir=@CMAKE_INSTALL_FULL_INCLUDEDIR@' \
        --replace-fail 'libdir=''${exec_prefix}/@CMAKE_INSTALL_LIBDIR@' 'libdir=@CMAKE_INSTALL_FULL_LIBDIR@'
    done
  '';

  outputs = [
    "out"
    "dev"
    "lib"
  ];

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    docbook-xsl
    libxslt
  ];

  buildInputs = [
    c-ares
    cjson
    libargon2
    libuuid
    libuv
    libwebsockets'
    openssl
    sqlite
    uthash
  ]
  ++ lib.optional withSystemd systemd;

  # libmosquitto's public headers include cjson
  propagatedBuildInputs = [ cjson ];

  cmakeEntries = {
    WITH_BUNDLED_DEPS = false;
    WITH_WEBSOCKETS = true;
    WITH_SYSTEMD = withSystemd;
    # upstream tests need extra python deps and fixed uids
    WITH_TESTS = false;
  };

  meta = {
    description = "Open source MQTT v3.1/3.1.1/5.0 broker";
    homepage = "https://mosquitto.org/";
    changelog = "https://github.com/eclipse-mosquitto/mosquitto/blob/v${finalAttrs.version}/ChangeLog.txt";
    license = lib.licenses.epl10;
    platforms = lib.platforms.unix;
    mainProgram = "mosquitto";
  };
})
