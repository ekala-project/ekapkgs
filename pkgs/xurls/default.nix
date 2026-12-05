{
  lib,
  buildGoModule,
  fetchFromGitHub,
  fetchpatch,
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

  patches = [
    (fetchpatch {
      name = "go-1.26.patch";
      url = "https://github.com/mvdan/xurls/commit/6fcda1fd6decab4a6bc49ced3b36d666cc57b7cf.patch";
      hash = "sha256-5X2mK9Xfjmu1kaZPeut4RE3r4ku6jRDwidtzRpF5Qis=";
    })
  ];

  ldflags = [
    "-s"
    "-w"
  ];

  meta = {
    description = "Extract urls from text";
    homepage = "https://github.com/mvdan/xurls";
    mainProgram = "xurls";
    license = lib.licenses.bsd3;
  };
})
