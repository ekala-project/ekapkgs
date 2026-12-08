{
  buildGoModule,
  fetchFromGitHub,
  lib,
}:
buildGoModule (finalAttrs: {
  pname = "litestream";
  version = "0.5.19";

  src = fetchFromGitHub {
    owner = "benbjohnson";
    repo = "litestream";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EGVeRauq6LmV35LxIvmNP6aAtaWjAOWq4ny9kKxvhUY=";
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
    platforms = lib.platforms.unix;
  };
})
