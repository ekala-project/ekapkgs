{
  lib,
  stdenv,
  fetchFromGitHub,
  callPackage,
  buildPackages,
  cmake,
  ninja,
  pkg-config,
  autoconf,
  automake,
  libtool,
  unzip,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "curl-impersonate";
  version = "2.4.2";

  outputs = [
    "out"
    "dev"
  ];

  src = fetchFromGitHub {
    owner = "lexiforest";
    repo = "curl-impersonate";
    tag = "v${finalAttrs.version}";
    hash = "sha256-FiDsI3q8YsJ2wKR8wfKvFHWUbRkKOboAo57f5X/hO/4=";
  };

  strictDeps = true;

  depsBuildBuild = lib.optionals (stdenv.buildPlatform != stdenv.hostPlatform) [
    buildPackages.stdenv.cc
  ];

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    ninja
    pkg-config
    autoconf
    automake
    libtool
    unzip
  ];

  # Upstream's CMake build downloads and statically links its own pinned
  # zlib, zstd, brotli, c-ares, boringssl, nghttp2, ngtcp2, nghttp3 and curl.
  # Point each ExternalProject at the matching prefetched source instead.
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      ${lib.concatStringsSep " \\\n      " (
        lib.mapAttrsToList (var: dep: "--replace-fail 'URL \"\${${var}}\"' 'URL \"file://${dep}\"'") (
          lib.filterAttrs (var: dep: lib.isDerivation dep && var != "libidn2") finalAttrs.passthru.deps
        )
      )}
  '';

  preConfigure = ''
    # Prebuild libidn2 (statically, with bundled libunistring) offline,
    # matching `make prepare-libidn2`.
    mkdir -p build/deps/downloads
    cp ${finalAttrs.passthru.deps.libidn2} build/deps/downloads/libidn2-2.3.7.tar.gz
    BUILD_DIR="$PWD/build" ./scripts/build-libidn2.sh
  '';

  cmakeEntries = {
    CURL_CA_BUNDLE = "/etc/ssl/certs/ca-certificates.crt";
  };

  postInstall = ''
    patchShebangs $out/bin

    # Drop the vestigial *-config script and the private static dependency archives
    rm $out/bin/curl-impersonate-config
    rm -r $out/lib/curl-impersonate
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck

    version_output=$($out/bin/curl-impersonate -V)
    echo "$version_output"
    for feature in zlib zstd brotli nghttp2 BoringSSL IDN; do
      echo "$version_output" | grep -q "$feature"
    done

    runHook postInstallCheck
  '';

  passthru = {
    deps = callPackage ./deps.nix { };
    # TODO(ekaos): replace with integrationTests
    # tests = { inherit (nixosTests) curl-impersonate; };
  };

  meta = {
    changelog = "https://github.com/lexiforest/curl-impersonate/releases/tag/${finalAttrs.src.tag}";
    description = "Special build of curl that can impersonate Chrome, Edge, Safari and Firefox";
    homepage = "https://github.com/lexiforest/curl-impersonate";
    license = with lib.licenses; [
      curl
      mit
    ];
    # TODO(ekapkgs): support darwin
    platforms = lib.platforms.linux;
    mainProgram = "curl-impersonate";
  };
})
