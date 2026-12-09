{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  rustPlatform,
  rustc,
  cargo,
  corrosion,
  libuuid,
  python3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "taskwarrior";
  version = "3.6.0";

  src = fetchFromGitHub {
    owner = "GothenburgBitFactory";
    repo = "taskwarrior";
    tag = "v${finalAttrs.version}";
    hash = "sha256-X2h87zC0LK+qxqF8jcXix2o5qRTNkL6HnXyc6Gy9JxE=";
    fetchSubmodules = true;
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    name = "${finalAttrs.pname}-${finalAttrs.version}-cargo-deps";
    inherit (finalAttrs) src;
    hash = "sha256-wPiXV0V6Yyoqm9oveDFd9qS3tdtxQiPOjRaC+sCPbeI=";
  };

  postUnpack = ''
    export CARGO_HOME=$PWD/.cargo
  '';

  failingTests = [
    "bash_completion.test.py"
  ];

  preConfigure = ''
    patchShebangs test
  ''
  + lib.optionalString (builtins.length finalAttrs.failingTests > 0) ''
    substituteInPlace test/CMakeLists.txt \
      ${lib.concatMapStringsSep "\\\n  " (t: "--replace-fail ${t} '' ") finalAttrs.failingTests}
  '';

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    cmake.configurePhaseHook
    rustPlatform.cargoSetupHook
    rustc
    cargo
  ];

  buildInputs = [
    corrosion
    libuuid
  ];

  cmakeEntries = {
    SYSTEM_CORROSION = true;
  };

  # The default config includes default.theme, which `task` looks up in its
  # compiled-in $out/share/doc/task/rc, so the tests must run after install
  doInstallCheck = true;

  preInstallCheck = ''
    make test_runner
  '';

  installCheckTarget = "test";

  nativeInstallCheckInputs = [
    python3
  ];

  postInstall = ''
    mkdir -p $out/share/vim-plugins
    mv $out/share/doc/task/scripts/vim $out/share/vim-plugins/task
    mkdir -p $out/share/nvim
    ln -s $out/share/vim-plugins/task $out/share/nvim/site
  '';

  meta = {
    changelog = "https://github.com/GothenburgBitFactory/taskwarrior/releases/tag/${finalAttrs.src.tag}";
    description = "Highly flexible command-line tool to manage TODO lists";
    homepage = "https://taskwarrior.org";
    license = lib.licenses.mit;
    mainProgram = "task";
    platforms = lib.platforms.unix;
  };
})
