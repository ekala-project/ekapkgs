{
  lib,
  fetchFromGitHub,
  buildGoModule,
}:

buildGoModule (finalAttrs: {
  pname = "SpoofDPI";
  version = "1.8.1";

  src = fetchFromGitHub {
    owner = "xvzc";
    repo = "SpoofDPI";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Fy2DnfTVzjv3SOhS+swuGNLULRrInIEeX16zenel1OU=";
  };

  vendorHash = "sha256-mncO0J2jJU2DsYWxGSYupjzKD2PrZRLZMTrk7LSvbOE=";

  meta = {
    homepage = "https://github.com/xvzc/SpoofDPI";
    description = "Simple and fast anti-censorship tool written in Go";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
  };
})
