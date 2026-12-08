{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "grcov";
  version = "0.10.9";

  src = fetchFromGitHub {
    owner = "mozilla";
    repo = "grcov";
    tag = "v${finalAttrs.version}";
    hash = "sha256-M9oZb1E0YjkOgQQapwxHt8ghl+FacmIlPrPeisRHKMc=";
  };

  cargoHash = "sha256-ZGrVjMB/71KCMc4a3m4wULaunlkj4/Z11raaZ1aTi0U=";

  # tests/test.rs runs ./target/release/grcov, but the binary is built under
  # the target triple
  preCheck = ''
    mkdir -p target/release
    ln -s ../${stdenv.hostPlatform.rust.cargoShortTarget}/release/grcov target/release/grcov
  '';

  checkFlags = [
    "--exact"
  ]
  ++ map (t: "--skip=${t}") [
    # These need llvm-profdata from rustup's llvm-tools component
    "llvm_tools::tests::test_llvm_aggregate_profraws"
    "llvm_tools::tests::test_profdatas_to_lcov"
    "llvm_tools::tests::test_profraws_to_lcov"
    "llvm_tools::tests::test_wrong_binary_file"
    # These compile C++ with both g++ and clang++ and compare against outputs
    # recorded for specific compiler versions
    "test_integration"
    "test_integration_zip_dir"
    "test_integration_zip_zip"
  ];

  meta = {
    description = "Rust tool to collect and aggregate code coverage data for multiple source files";
    mainProgram = "grcov";
    homepage = "https://github.com/mozilla/grcov";
    license = lib.licenses.mpl20;
    platforms = lib.platforms.unix;
  };
})
