{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "ddns-go";
  version = "7.0.8";

  src = fetchFromGitHub {
    owner = "jeessy2";
    repo = "ddns-go";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8MkP8yUWNjKnoDFIyTmxtdaVJZ/IK4fGtWy/N7yXqnE=";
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
