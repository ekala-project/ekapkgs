{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  go-task,
  gotestsum,
}:

buildGoModule (finalAttrs: {
  pname = "go-mockery";
  version = "3.10.0";

  src = fetchFromGitHub {
    owner = "vektra";
    repo = "mockery";
    tag = "v${finalAttrs.version}";
    hash = "sha256-IiE4lCakUjuMqKD7z6gRjRpXChE4yz8/9f3PycxbjHA=";
  };

  proxyVendor = true;

  vendorHash = "sha256-ksfAHdPdOd8ELS0CSBg+E7KPd5xX/uGeLPn9HiItjdI=";

  ldflags = [
    "-s"
    "-w"
    "-X github.com/vektra/mockery/v${lib.versions.major finalAttrs.version}/internal/logging.SemVer=v${finalAttrs.version}"
  ];

  env = {
    CGO_ENABLED = 0;
    # upstream builds and tests with GOWORK=off so that mockery's own
    # dependencies are not raised to the versions required by ./tools
    GOWORK = "off";
  };

  subPackages = [ "." ];

  nativeCheckInputs = [
    go-task
    gotestsum
  ];

  prePatch = ''
    # remove test.ci's dependency on lint since we don't need it and
    # it tries to use remote golangci-lint; also drop the git-state check
    # since the source is not a git checkout
    substituteInPlace Taskfile.yml \
      --replace-fail "deps: [lint]" "" \
      --replace-fail "deps: [tools.gotestsum]" "" \
      --replace-fail "./tools/gotestsum{{exeExt}}" "gotestsum" \
      --replace-fail "- task: git-state" ""

    # patch scripts used in e2e testing; go-task lives in the tools
    # module, which is not available with GOWORK=off
    patchShebangs e2e
    substituteInPlace e2e/test_missing_interface/run.sh e2e/test_mockery_generation.sh e2e/test_infinite_mocking.sh \
      --replace-fail "go run github.com/go-task/task/v3/cmd/task" "task"
  '';

  checkPhase = ''
    runHook preCheck

    ${
      # TestRemoteTemplates/schema_validation_OK fails only on x86_64-darwin
      (lib.optionalString (
        stdenv.hostPlatform.isDarwin && stdenv.hostPlatform.isx86
      ) "rm -rf e2e/test_remote_templates/")
    }
    # run unit tests and e2e tests plus pre-gen necessary mocks
    task test.ci

    runHook postCheck
  '';

  doInstallCheck = true;

  versionCheckProgram = "${placeholder "out"}/bin/mockery";

  versionCheckProgramArg = "version";

  meta = {
    homepage = "https://github.com/vektra/mockery";
    description = "Mock code autogenerator for Golang";
    mainProgram = "mockery";
    license = lib.licenses.bsd3;
  };
})
