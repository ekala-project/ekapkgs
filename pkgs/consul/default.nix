{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule rec {
  pname = "consul";
  version = "2.1.1";

  src = fetchFromGitHub {
    owner = "hashicorp";
    repo = "consul";
    tag = "v${version}";
    hash = "sha256-PRQLOMJoayju4qcBFoXQeSdZ2ll4P7FHBaEmisR5Wfc=";
  };

  subPackages = [
    "."
    "connect/certgen"
  ];

  vendorHash = "sha256-vOqeucanPgA9/x+lspcpLV0g4ylhxZefMCKsNVRDB0w=";

  ldflags = [
    "-X github.com/hashicorp/consul/version.GitDescribe=v${version}"
    "-X github.com/hashicorp/consul/version.Version=${version}"
    "-X github.com/hashicorp/consul/version.VersionPrerelease="
  ];

  meta = {
    description = "Tool for service discovery, monitoring and configuration";
    homepage = "https://www.consul.io/";
    platforms = lib.platforms.linux;
    license = lib.licenses.bsl11;
    mainProgram = "consul";
  };
}
