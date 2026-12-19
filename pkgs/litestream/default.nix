{
  buildGoModule,
  fetchFromGitHub,
  lib,
}:
buildGoModule (finalAttrs: {
  pname = "litestream";
  version = "0.5.21";

  src = fetchFromGitHub {
    owner = "benbjohnson";
    repo = "litestream";
    tag = "v${finalAttrs.version}";
    hash = "sha256-zOTgqUa1+2SG2IlkPe/ujx3RZxfZ/LTqSyWT6pAci5U=";
  };

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${finalAttrs.version}"
  ];

  vendorHash = "sha256-DwOwa/dbkiVgZ7kaHbLpAyHMmnjeCIpIAzYGV4z1DWY=";

  meta = {
    description = "Streaming replication for SQLite";
    mainProgram = "litestream";
    license = lib.licenses.asl20;
    homepage = "https://litestream.io/";
    platforms = lib.platforms.unix;
  };
})
