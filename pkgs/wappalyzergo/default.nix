{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "wappalyzergo";
  version = "0.3.14";

  src = fetchFromGitHub {
    owner = "projectdiscovery";
    repo = "wappalyzergo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zg0Hf2TLK60dr6PKaWQNCyo8/6y5ngmkqy6xaJqzbKo=";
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
