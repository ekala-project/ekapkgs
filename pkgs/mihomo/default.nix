{
  lib,
  fetchFromGitHub,
  buildGoModule,
  fetchpatch,
}:

buildGoModule rec {
  pname = "mihomo";
  version = "1.19.35";

  src = fetchFromGitHub {
    owner = "MetaCubeX";
    repo = "mihomo";
    tag = "v${version}";
    hash = "sha256-9qdvpoXf/dfU8UjiHXNicX+l5t5eArSjPpZQI7X7DW0=";
  };

  vendorHash = "sha256-a1YA0QtLPLDMMoixidqeMQEAlWZjsYKkXxuBJm66tmU=";

  excludedPackages = [ "./test" ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/metacubex/mihomo/constant.Version=${version}"
  ];

  tags = [
    "with_gvisor"
  ];

  # network required

  passthru.tests = {
  };

  meta = {
    description = "Rule-based tunnel in Go";
    homepage = "https://github.com/MetaCubeX/mihomo/tree/Alpha";
    license = lib.licenses.gpl3Only;
    mainProgram = "mihomo";
  };
}
