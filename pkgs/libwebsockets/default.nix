{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  openssl,
  zlib,
  libuv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libwebsockets";
  version = "5.1.0";

  src = fetchFromGitHub {
    owner = "warmcat";
    repo = "libwebsockets";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8UY0UHdzlc4DXB5YNc5dUj2u5BfLXK5JJfCrncP4UzM=";
  };

  outputs = [
    "out"
    "dev"
  ];

  buildInputs = [
    openssl
    zlib
    libuv
  ];

  enableParallelBuilding = false;

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
  ];

  cmakeEntries = {
    LWS_WITH_PLUGINS = true;
    LWS_WITH_IPV6 = true;
    LWS_WITH_SOCKS5 = true;
    DISABLE_WERROR = true;
    LWS_BUILD_HASH = "no_hash";
    LWS_WITHOUT_TESTAPPS = true;
    LWS_WITH_MINIMAL_EXAMPLES = false;
    # HTTP/3 (new default in 5.x) forces the GnuTLS backend alongside OpenSSL
    LWS_WITH_HTTP3 = false;
  };

  cmakeFlags = (
    if stdenv.hostPlatform.isStatic then
      [ "-DLWS_WITH_SHARED=OFF" ]
    else
      [
        "-DLWS_WITH_STATIC=OFF"
        "-DLWS_LINK_TESTAPPS_DYNAMIC=ON"
      ]
  );

  meta = {
    description = "Light, portable C library for websockets";
    homepage = "https://libwebsockets.org/";
    license = with lib.licenses; [
      mit
      publicDomain
      bsd3
      asl20
    ];
    platforms = lib.platforms.all;
  };
})
