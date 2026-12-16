{
  buildGoModule,
  fetchFromGitHub,
  lib,
  testers,
}:

buildGoModule (finalAttrs: {
  pname = "protoc-gen-go-grpc";
  version = "1.86.0";

  modRoot = "cmd/protoc-gen-go-grpc";

  src = fetchFromGitHub {
    owner = "grpc";
    repo = "grpc-go";
    tag = "v${finalAttrs.version}";
    hash = "sha256-udcHITQ9vacWpXnjnDMhVXkVs8n+EIzppeyrqsD6cUE=";
  };

  vendorHash = "sha256-j2ez8e492NqXdgzFXNJwcDZYHXr+kXXME0HuQ97ZZ9Y=";

  ldflags = [
    "-s"
    "-w"
  ];

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
  };

  meta = {
    description = "Go language implementation of gRPC. HTTP/2 based RPC";
    homepage = "https://grpc.io/";
    license = lib.licenses.asl20;
    mainProgram = "protoc-gen-go-grpc";
  };
})
