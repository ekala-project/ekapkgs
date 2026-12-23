{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "nats-server";
  version = "2.15.4";

  src = fetchFromGitHub {
    owner = "nats-io";
    repo = "nats-server";
    tag = "v${finalAttrs.version}";
    hash = "sha256-SU1qi6/xgWCyhE07tRhfkYzdXMGxtEVV7r2aCoZ6dW8=";
  };

  vendorHash = "sha256-yqMaVFTmQmBqjMzCtGlfNR9phjdhLSyzm37uAwfX5so=";

  meta = {
    description = "High-Performance server for NATS";
    mainProgram = "nats-server";
    homepage = "https://nats.io/";
    changelog = "https://github.com/nats-io/nats-server/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
  };
})
