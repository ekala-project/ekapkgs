{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "ddns-go";
  version = "7.0.10";

  src = fetchFromGitHub {
    owner = "jeessy2";
    repo = "ddns-go";
    tag = "v${finalAttrs.version}";
    hash = "sha256-sp4ngzrjIx67EbSeKIvyebZZ7SJjB07olpia4j4pIeE=";
  };

  vendorHash = "sha256-A0NNBqEySsfyeo048gCw6z2dFvwiCY5gWEhOn5z7uL4=";

  ldflags = [
    "-X main.version=${finalAttrs.version}"
  ];

  # TestLookupHost resolves cloudflare.com, which needs network access
  checkFlags = [ "-skip=^TestLookupHost$" ];

  meta = {
    homepage = "https://github.com/jeessy2/ddns-go";
    description = "Simple and easy to use DDNS";
    license = lib.licenses.mit;
    mainProgram = "ddns-go";
  };
})
