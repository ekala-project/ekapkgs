{
  lib,
  buildGoModule,
  fetchFromGitHub,
  bashInteractive,
}:

buildGoModule (finalAttrs: {
  pname = "vale";
  version = "3.34.0";

  subPackages = [ "cmd/vale" ];

  src = fetchFromGitHub {
    owner = "errata-ai";
    repo = "vale";
    tag = "v${finalAttrs.version}";
    hash = "sha256-UFZbaTH9R7aF1q54POrCUn+1UrizVszVgE4hQy0ulPI=";
  };

  vendorHash = "sha256-j3uOiSOy9pFz3QWUo0qVWA8hUKDNq78vnzIAzVqTr+g=";

  ldflags = [
    "-s"
    "-X main.version=${finalAttrs.version}"
  ];

  # TestBashCompletion sources the completion script, which needs the
  # `complete`/`compgen` builtins only present in interactive bash
  nativeCheckInputs = [ bashInteractive ];

  checkFlags = [
    "-skip"
    # require network access
    "^(TestNoPkgFound|TestLibrary)$"
  ];

  meta = {
    description = "Syntax-aware linter for prose built with speed and extensibility in mind";
    homepage = "https://vale.sh/";
    mainProgram = "vale";
    license = lib.licenses.mit;
  };
})
