{
  lib,
  fetchFromGitHub,
  buildGoModule,
  writableTmpDirAsHomeHook,
}:

buildGoModule (finalAttrs: {
  pname = "gh-dash";
  version = "4.28.1";

  src = fetchFromGitHub {
    owner = "dlvhdr";
    repo = "gh-dash";
    tag = "v${finalAttrs.version}";
    hash = "sha256-P+tC4jCFvzsCjfo9oVbQSzIbG4hj/PgrTpSB73Z3+/I=";
  };

  vendorHash = "sha256-KtX46koRoAJxhCRWO93BYW3CirpV4BJFATM03CAB83Y=";

  ldflags = [
    "-s"
    "-w"
    "-X github.com/dlvhdr/gh-dash/v4/cmd.Version=${finalAttrs.version}"
  ];

  checkFlags = [
    # requires network
    "-skip=TestFullOutput"
  ];

  nativeCheckInputs = [ writableTmpDirAsHomeHook ];

  meta = {
    changelog = "https://github.com/dlvhdr/gh-dash/releases/tag/${finalAttrs.src.rev}";
    description = "Github Cli extension to display a dashboard with pull requests and issues";
    homepage = "https://www.gh-dash.dev";
    license = lib.licenses.mit;
    mainProgram = "gh-dash";
  };
})
