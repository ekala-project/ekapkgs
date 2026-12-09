{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  pkg-config,
  openssl,
  libxml2,
  python3,
  libuuid,
  curl,
  gsoap,
  nlohmann_json,
  zlib,
  enableTools ? true,
  # Use libcurl instead of libneon
  # Note that the libneon used is bundled in the project
  # See https://github.com/cern-fts/davix/issues/23
  defaultToLibcurl ? false,
  enableIpv6 ? true,
  enableTcpNodelay ? true,
  # Build davix_copy.so
  enableThirdPartyCopy ? false,
}:

let
  boolToUpper = b: lib.toUpper (lib.boolToString b);
in
stdenv.mkDerivation (finalAttrs: {
  version = "0.9.0";
  pname = "davix" + lib.optionalString enableThirdPartyCopy "-copy";

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    pkg-config
    python3
  ];

  buildInputs = [
    curl
    libxml2
    nlohmann_json
    openssl
    zlib
  ]
  ++ lib.optional (!stdenv.hostPlatform.isDarwin) libuuid
  ++ lib.optional enableThirdPartyCopy gsoap;

  src = fetchFromGitHub {
    owner = "cern-fts";
    repo = "davix";
    tag = "R_${lib.replaceStrings [ "." ] [ "_" ] finalAttrs.version}";
    hash = "sha256-pqolkzqLeqLFuVVi6+6lA30niEgjbcXnDkm7fFOEzVs=";
  };

  preConfigure = ''
    find . -mindepth 1 -maxdepth 1 -type f -name "patch*.sh" -print0 | while IFS= read -r -d ''' file; do
      patchShebangs "$file"
    done
  '';

  cmakeFlags = [
    "-DDAVIX_TESTS=OFF"
    "-DENABLE_TOOLS=${boolToUpper enableTools}"
    "-DEMBEDDED_LIBCURL=OFF"
    "-DLIBCURL_BACKEND_BY_DEFAULT=${boolToUpper defaultToLibcurl}"
    "-DENABLE_IPV6=${boolToUpper enableIpv6}"
    "-DENABLE_TCP_NODELAY=${boolToUpper enableTcpNodelay}"
    "-DENABLE_THIRD_PARTY_COPY=${boolToUpper enableThirdPartyCopy}"
  ];

  # Transitive dependency of gsoap (only supports static library builds)
  env.NIX_LDFLAGS = "-lz";

  meta = {
    description = "Toolkit for Http-based file management";

    longDescription = "Davix is a toolkit designed for file
    operations with Http based protocols (WebDav, Amazon S3, ...).
    Davix provides an API and a set of command line tools";

    license = lib.licenses.lgpl2Plus;
    homepage = "https://github.com/cern-fts/davix";
    changelog = "https://github.com/cern-fts/davix/blob/R_${
      lib.replaceStrings [ "." ] [ "_" ] finalAttrs.version
    }/RELEASE-NOTES.md";
    platforms = lib.platforms.all;
  };
})
