{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "xurls";
  version = "2.7.0";

  src = fetchFromGitHub {
    owner = "mvdan";
    repo = "xurls";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fWpIPIRpWcMiAzkj1IWJ4KXCDBzA1Z9EpvROnHMcv4A=";
  };

  vendorHash = "sha256-Y6h7CSpm8YM5QJlZhasMQFpM/ElBBL3bh0aCXfN6beU=";

  ldflags = [
    "-s"
    "-w"
  ];

  meta = {
    description = "Extract urls from text";
    homepage = "https://github.com/mvdan/xurls";
    mainProgram = "xurls";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
  };
})
