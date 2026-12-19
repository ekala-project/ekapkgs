{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "goshs";
  version = "2.1.9";

  src = fetchFromGitHub {
    owner = "goshs-labs";
    repo = "goshs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-btfpsPPZyqzs+UkBDT5moOflvN+2eBFWWvpPVPYM0i4=";
  };

  vendorHash = "sha256-mLltMld4/AhvEQ3nztB4cHSqGheATA3/zT7e9DXkHtQ=";

  ldflags = [ "-s" ];

  preCheck = ''
    # Possible race condition
    rm integration/integration_test.go
    # This is handled by nixpkgs
    rm update/update_test.go
  '';

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    # utils_test.go:62: route ip+net: no such network interface
    # does not work in sandbox even with __darwinAllowLocalNetworking
    "-skip=^TestGetIPv4Addr$"
  ];

  versionCheckProgramArg = [ "-v" ];

  meta = {
    description = "Simple, yet feature-rich web server written in Go";
    homepage = "https://goshs.de";
    changelog = "https://github.com/goshs-labs/goshs/releases/tag/${finalAttrs.src.rev}";
    license = lib.licenses.mit;
    mainProgram = "goshs";
    platforms = lib.platforms.unix;
  };
})
