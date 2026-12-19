{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "goose";
  version = "3.30.2";

  src = fetchFromGitHub {
    owner = "pressly";
    repo = "goose";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6DK92Dcm7EBlSxkUXRTyFELW8boh/hfCGY48r46bYS4=";
  };

  proxyVendor = true;

  vendorHash = "sha256-P++7aP2OB2tVc/wm3eipfk+R3lmk5byBi8cU6/ngbX8=";

  postPatch = ''
    rm -r tests/gomigrations
  '';

  subPackages = [
    "cmd/goose"
  ];

  ldflags = [
    "-s"
    "-w"
    "-X=main.version=${finalAttrs.version}"
  ];

  meta = {
    description = "Database migration tool which supports SQL migrations and Go functions";
    homepage = "https://pressly.github.io/goose/";
    license = lib.licenses.bsd3;
    mainProgram = "goose";
    platforms = lib.platforms.unix;
  };
})
