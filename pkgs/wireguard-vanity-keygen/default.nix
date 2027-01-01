{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule rec {
  pname = "wireguard-vanity-keygen";
  version = "1.1.0";

  src = fetchFromGitHub {
    owner = "axllent";
    repo = "wireguard-vanity-keygen";
    tag = "v${version}";
    hash = "sha256-G6uEgJ0e7AVCLSWVxnhJPCx/a6Yu3a+q8jHIsvdb2xU=";
  };

  vendorHash = "sha256-UCL7eOaZE+LU/AIXHZdEYY1Ea+DzwfJ31jsVDocllcY=";

  ldflags = [
    "-s"
    "-w"
    "-X main.appVersion=${version}"
  ];

  meta = {
    description = "WireGuard vanity key generator";
    homepage = "https://github.com/axllent/wireguard-vanity-keygen";
    license = lib.licenses.mit;
    mainProgram = "wireguard-vanity-keygen";
  };
}
