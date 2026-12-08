{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "wappalyzergo";
  version = "0.3.13";

  src = fetchFromGitHub {
    owner = "projectdiscovery";
    repo = "wappalyzergo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-s+bRq7ZtRe+pigyKBCCqV7I2EN+JnvGfDt1Q9pFRVfI=";
  };

  vendorHash = "sha256-BQbw+mNQAKMsyyzgKTXGRntnxfCyMrUzyc8BIcSisK0=";

  ldflags = [ "-s" ];

  meta = {
    description = "Implementation of the Wappalyzer Technology Detection Library";
    homepage = "https://github.com/projectdiscovery/wappalyzergo";
    changelog = "https://github.com/projectdiscovery/wappalyzergo/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "wappalyzergo";
    platforms = lib.platforms.unix;
  };
})
