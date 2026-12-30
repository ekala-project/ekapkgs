{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "wappalyzergo";
  version = "0.3.16";

  src = fetchFromGitHub {
    owner = "projectdiscovery";
    repo = "wappalyzergo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8MMn66nGPXCwdwtJfOozIze2U0y5BSSFsJc77ha/x3w=";
  };

  vendorHash = "sha256-4S6vqrW4b21pGTWcdfhyMZ4+H5oSW+SdRUlvZRBaBrE=";

  ldflags = [ "-s" ];

  meta = {
    description = "Implementation of the Wappalyzer Technology Detection Library";
    homepage = "https://github.com/projectdiscovery/wappalyzergo";
    changelog = "https://github.com/projectdiscovery/wappalyzergo/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "wappalyzergo";
  };
})
