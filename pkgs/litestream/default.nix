{
  buildGoModule,
  fetchFromGitHub,
  lib,
}:
buildGoModule (finalAttrs: {
  pname = "litestream";
  version = "0.5.20";

  src = fetchFromGitHub {
    owner = "benbjohnson";
    repo = "litestream";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9az7NhG9bz9rHvkUTRLgPNmrp6bLMiNYNRN0Dbs2pUo=";
  };

  ldflags = [
    "-s"
    "-w"
    "-X main.Version=${finalAttrs.version}"
  ];

  vendorHash = "sha256-tK5+dTwWV+aKhkV2rKorLpeDufTDLTRBJ7CG0cDU6e8=";

  meta = {
    description = "Streaming replication for SQLite";
    mainProgram = "litestream";
    license = lib.licenses.asl20;
    homepage = "https://litestream.io/";
  };
})
