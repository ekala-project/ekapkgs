{
  stdenv,
  lib,
  fetchFromGitHub,
  cmake,
  docbook_xsl,
  libxslt,
  c-ares,
  cjson,
  libuuid,
  libuv,
  libwebsockets,
  openssl,
  withSystemd ? lib.meta.availableOn stdenv.hostPlatform systemd,
  systemd,
  uthash,
}:

let
  # Mosquitto needs external poll enabled in libwebsockets.
  libwebsockets' = libwebsockets.overrideAttrs (old: {
    cmakeEntries = {
      LWS_WITH_EXTERNAL_POLL = true;
      LWS_WITH_HTTP2 = false;
      # HTTP/3 (default since libwebsockets 5.x) forces the GnuTLS backend
      LWS_WITH_HTTP3 = false;
    };

    cmakeFlags = old.cmakeFlags;
  });

in
stdenv.mkDerivation rec {
  pname = "mosquitto";
  version = "2.0.21";

  src = fetchFromGitHub {
    owner = "eclipse";
    repo = "mosquitto";
    tag = "v${version}";
    hash = "sha256-E47NqiaMk67pNgf151DMhQ4DMyLvfzrECEQtk3jASPU=";
  };

  postPatch = ''
    for f in html manpage ; do
      substituteInPlace man/$f.xsl \
        --replace http://docbook.sourceforge.net/release/xsl/current ${docbook_xsl}/share/xml/docbook-xsl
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
    docbook_xsl
    libxslt
  ];

  buildInputs = [
    c-ares
    cjson
    libuuid
    libuv
    libwebsockets'
    openssl
    uthash
  ]
  ++ lib.optional withSystemd systemd;

  cmakeFlags = [
    (lib.cmakeBool "WITH_BUNDLED_DEPS" false)
    (lib.cmakeBool "WITH_WEBSOCKETS" true)
    (lib.cmakeBool "WITH_SYSTEMD" withSystemd)
  ];

  postFixup = ''
    sed -i "s|^prefix=.*|prefix=$lib|g" $dev/lib/pkgconfig/*.pc
  '';

  meta = {
    description = "Open source MQTT v3.1/3.1.1/5.0 broker";
    homepage = "https://mosquitto.org/";
    changelog = "https://github.com/eclipse/mosquitto/blob/v${version}/ChangeLog.txt";
    license = lib.licenses.epl10;
    platforms = lib.platforms.unix;
    mainProgram = "mosquitto";
  };
}
