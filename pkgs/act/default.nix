{
  lib,
  fetchFromGitHub,
  buildGoModule,
  gitMinimal,
}:

buildGoModule (finalAttrs: {
  pname = "act";
  version = "0.2.99";

  src = fetchFromGitHub {
    owner = "nektos";
    repo = "act";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tXfxzDtd45TRNv+sOxyQ3otPAKJu1siuBA9Zy5C+sIw=";
  };

  vendorHash = "sha256-qxR/rveiXZAqtQfapqtcW81QlJxvQdn+Hv3VGpcSPyA=";

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  checkFlags = [
    # upstream's switch for the integration tests that need docker and network
    "-short"
    # TestHandler* get the cache server's address from the outbound IP, and the
    # sandbox has no global unicast address; the clone and action cache tests
    # fetch from github.com
    "-skip=^(TestHandler|TestHandler_gcCache|TestHandler_UnauthorizedAccess|TestGitCloneExecutor|TestCloneIfRequired|TestActionCache)$"
  ];

  # the git tests create repositories
  nativeCheckInputs = [ gitMinimal ];

  # cmd tests create the config directory under $HOME, and the git tests
  # commit (upstream only sets an identity on GitHub Actions)
  preCheck = ''
    export HOME=$(mktemp -d)
    git config --global user.name "Unit Test"
    git config --global user.email test@test.com
  '';

  meta = {
    description = "Run your GitHub Actions locally";
    mainProgram = "act";
    homepage = "https://github.com/nektos/act";
    changelog = "https://github.com/nektos/act/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
})
