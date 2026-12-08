{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule rec {
  pname = "blackbox_exporter";
  version = "0.30.0";

  rev = "v${version}";

  src = fetchFromGitHub {
    inherit rev;
    owner = "prometheus";
    repo = "blackbox_exporter";
    sha256 = "sha256-csnbOoetuBWgG59wAHuEhEdOvUluPsMaNKABf0vlA3I=";
  };

  vendorHash = "sha256-o1jii1wblOZqB6OW7ygsBGc8wy0QFzZv19wS4Sehgk0=";

  ldflags = [
    "-s"
    "-w"
    "-X github.com/prometheus/common/version.Version=${version}"
    "-X github.com/prometheus/common/version.Revision=${rev}"
    "-X github.com/prometheus/common/version.Branch=unknown"
    "-X github.com/prometheus/common/version.BuildUser=nix@nixpkgs"
    "-X github.com/prometheus/common/version.BuildDate=unknown"
  ];

  # -short skips the tests upstream marks as network dependent (DNS lookups of
  # ipv6.google.com, redirects to https://prometheus.io); the sandbox has no network
  checkFlags = [ "-short" ];

  meta = {
    description = "Blackbox probing of endpoints over HTTP, HTTPS, DNS, TCP and ICMP";
    mainProgram = "blackbox_exporter";
    homepage = "https://github.com/prometheus/blackbox_exporter";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
  };
}
