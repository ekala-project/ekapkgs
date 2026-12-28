{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule rec {
  pname = "vale";
  version = "3.33.2";

  subPackages = [ "cmd/vale" ];

  src = fetchFromGitHub {
    owner = "errata-ai";
    repo = "vale";
    tag = "v${version}";
    hash = "sha256-tVwx/le3YFp8dXDM7g8wwFiu0KWXgcZUiX21sICmDwo=";
  };

  vendorHash = "sha256-j3uOiSOy9pFz3QWUo0qVWA8hUKDNq78vnzIAzVqTr+g=";

  ldflags = [
    "-s"
    "-X main.version=${version}"
  ];

  meta = {
    description = "Syntax-aware linter for prose built with speed and extensibility in mind";
    homepage = "https://vale.sh/";
    mainProgram = "vale";
    license = lib.licenses.mit;
  };
}
