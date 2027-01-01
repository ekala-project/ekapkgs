{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "goshs";
  version = "2.2.0";

  src = fetchFromGitHub {
    owner = "goshs-labs";
    repo = "goshs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ne55PGrSkmPaogcrwxnIOF6tY0Wst8vawwPR6uu8tTM=";
  };

  vendorHash = "sha256-vY+8me7K80FzwwQgWNueOTgso3LPX9mu96iWpmgThBo=";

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
  };
})
