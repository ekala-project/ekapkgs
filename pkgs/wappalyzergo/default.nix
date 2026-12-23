{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "wappalyzergo";
  version = "0.3.15";

  src = fetchFromGitHub {
    owner = "projectdiscovery";
    repo = "wappalyzergo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-dE702udAjWI0FEpkWwleafOS7A2WUzqERIe2QKVB770=";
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
