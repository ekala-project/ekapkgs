{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchpatch,
  cmake,
  which,
  m4,
  python3,
  bison,
  flex,
  llvmPackages_22,
  ncurses,
  onetbb ? null,
  testedTargets ?
    if stdenv.hostPlatform.isAarch64 || stdenv.hostPlatform.isAarch32 then
      [ "neon-i32x4" ]
    else
      [ "sse2-i32x4" ],
}:

let
  # ispc 1.31 supports LLVM 20.1 - 22.1
  llvmPackages = llvmPackages_22;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "ispc";
  version = "1.31.0";

  src = fetchFromGitHub {
    owner = "ispc";
    repo = "ispc";
    tag = "v${finalAttrs.version}";
    hash = "sha256-n1zWokIuZEDJZN/KH3jxnIhgUo8iKDfZwiQnXZdxhL8=";
  };

  patches = [
    # run_tests.py: don't lose (and then hang on) results still being flushed
    # by the worker processes; included in 1.32.0
    (fetchpatch {
      url = "https://github.com/ispc/ispc/commit/fb1fb5eca3254a47e6bac5e1746d5ca2d4bbe784.patch";
      hash = "sha256-keaWYCR9WKF5fYUqCZw6Tz8vMLAHUFQIgDapDQsY99Q=";
    })
  ];

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    which
    m4
    bison
    flex
    python3
    llvmPackages.libllvm.dev
  ];

  buildInputs =
    with llvmPackages;
    [
      libllvm
      libclang
    ]
    ++ lib.optionals (llvmPackages ? openmp) [ llvmPackages.openmp ]
    ++ [
      ncurses
    ]
    ++ lib.optionals (onetbb != null) [ onetbb ];

  inherit testedTargets;

  # fixCmakeFiles would rewrite the src/opt/ source paths to src/var/empty/
  dontFixCmake = true;

  doCheck = true;

  hardeningDisable = [ "strictoverflow" ];

  checkPhase = ''
    export ISPC_HOME=$PWD/bin
    for target in $testedTargets
    do
      echo "Testing target $target"
      echo "================================"
      echo
      (cd ../
       PATH=${llvmPackages.clang}/bin:$PATH python scripts/run_tests.py -t $target --non-interactive --verbose --file=test_output.log
       fgrep -q "No new fails"  test_output.log || exit 1)
    done
  '';

  cmakeEntries = {
    FILE_CHECK_EXECUTABLE = "${llvmPackages.llvm}/bin/FileCheck";
    LLVM_AS_EXECUTABLE = "${llvmPackages.llvm}/bin/llvm-as";
    LLVM_CONFIG_EXECUTABLE = "${llvmPackages.llvm.dev}/bin/llvm-config";
    CLANG_EXECUTABLE = "${llvmPackages.clang}/bin/clang";
    CLANGPP_EXECUTABLE = "${llvmPackages.clang}/bin/clang++";
    ISPC_INCLUDE_EXAMPLES = false;
    ISPC_INCLUDE_UTILS = false;
    XE_ENABLED = false;
  };

  cmakeFlags = [
    (lib.cmakeBool "ARM_ENABLED" (stdenv.hostPlatform.isAarch64 || stdenv.hostPlatform.isAarch32))
    (lib.cmakeBool "X86_ENABLED" (stdenv.hostPlatform.isx86_64 || stdenv.hostPlatform.isx86_32))
  ];

  meta = {
    description = "Intel 'Single Program, Multiple Data' Compiler, a vectorised language";
    homepage = "https://ispc.github.io/";
    changelog = "https://github.com/ispc/ispc/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.bsd3;
    mainProgram = "ispc";
    platforms = lib.platforms.linux;
  };
})
