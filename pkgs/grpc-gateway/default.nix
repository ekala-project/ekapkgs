{
  buildGoModule,
  fetchFromGitHub,
  lib,
}:

buildGoModule (finalAttrs: {
  pname = "grpc-gateway";
  version = "2.35.0";

  src = fetchFromGitHub {
    owner = "grpc-ecosystem";
    repo = "grpc-gateway";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-4xxMNAv15zMD5cQrXeEyM4rsn3cJA0MeOA4VCwMMW2U=";
  };

  vendorHash = "sha256-ZClNPKyvDzNFugBD8P8AhScJOQT/GnB7p6u+Gs/EE+k=";

  ldflags = [
    "-X=main.version=${finalAttrs.version}"
    "-X=main.date=1970-01-01T00:00:00Z"
    "-X=main.commit=${finalAttrs.version}"
  ];

  meta = {
    description = "GRPC to JSON proxy generator plugin for Google Protocol Buffers";
    homepage = "https://github.com/grpc-ecosystem/grpc-gateway";
    license = lib.licenses.bsd3;
  };
})
