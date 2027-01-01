{
  buildGoModule,
  fetchFromGitHub,
  lib,
}:
buildGoModule (finalAttrs: {
  pname = "litestream";
  version = "0.5.22";

  src = fetchFromGitHub {
    owner = "benbjohnson";
    repo = "litestream";
    tag = "v${finalAttrs.version}";
    hash = "sha256-QqH0SxEUT2riDFCpWyZOhGC2zEvdqtFQ7o0nDChbP6E=";
  };

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${finalAttrs.version}"
  ];

  vendorHash = "sha256-aeM/oSaAzjTlrT3rzfufTwawaUta/c4fpNXahAlrPtU=";

  meta = {
    description = "Streaming replication for SQLite";
    mainProgram = "litestream";
    license = lib.licenses.asl20;
    homepage = "https://litestream.io/";
  };
})
