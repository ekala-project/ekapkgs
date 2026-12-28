{
  lib,
  stdenv,
  fetchurl,
  cmake,
  ninja,
  pkg-config,
  perl,
  protobuf,
  python3,
  makeWrapper,
  brotli,
  fmt,
  gtest,
  libusb1,
  lz4,
  pcre2,
  zlib,
  zstd,
  cpio,
  gzip,
  openssl,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "android-tools";
  version = "37.0.1";

  # The release archive includes the patched Android platform sources.
  src = fetchurl {
    url = "https://github.com/nmeum/android-tools/releases/download/${finalAttrs.version}/android-tools-${finalAttrs.version}.tar.xz";
    hash = "sha256-v5ZH3Zzf6/lUB2XAdcACtKViuukR0ibvR75Ns4o3zAM=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    ninja
    pkg-config
    perl
    protobuf # protoc
    makeWrapper
  ];

  buildInputs = [
    brotli
    fmt
    gtest
    libusb1
    lz4
    pcre2
    protobuf
    python3
    zlib
    zstd
  ];

  # repack_bootimg calls mkbootfs, which ships in the source archive but
  # has only an Android.bp build definition. Reuse the existing CMake targets.
  postPatch = ''
    cat >> vendor/CMakeLists.txt <<'EOF'
    add_executable(mkbootfs core/mkbootfs/mkbootfs.cpp)
    target_link_libraries(mkbootfs PRIVATE libcutils libbase liblog)
    install(TARGETS mkbootfs DESTINATION bin)
    EOF
    substituteInPlace vendor/mkbootimg/repack_bootimg.py \
      --replace-fail "'toybox', 'cpio'" "'cpio', '--no-absolute-filenames'"
  '';

  postFixup = ''
    wrapProgram "$out/bin/avbtool" --prefix PATH : "${lib.makeBinPath [ openssl ]}"
    wrapProgram "$out/bin/mkdtboimg" --prefix PATH : "${lib.makeBinPath [ lz4 ]}"
    wrapProgram "$out/bin/repack_bootimg" --prefix PATH : "$out/bin:${
      lib.makeBinPath [
        cpio
        gzip
        lz4
      ]
    }"
  '';

  passthru = {
    ekapkgs-update.github-repo = "nmeum/android-tools";

    tests = {
      adb = testers.testVersion {
        package = finalAttrs.finalPackage;
        command = "adb version";
      };
      fastboot = testers.testVersion {
        package = finalAttrs.finalPackage;
        command = "fastboot --version";
      };
    };
  };

  meta = {
    description = "Android platform utilities including adb, fastboot and boot image tools";
    homepage = "https://github.com/nmeum/android-tools";
    changelog = "https://github.com/nmeum/android-tools/releases/tag/${finalAttrs.version}";
    license = with lib.licenses; [
      asl20
      unicode-dfs-2015
      mit
    ];
    mainProgram = "adb";
    platforms = lib.platforms.linux;
  };
})
