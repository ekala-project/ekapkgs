{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "dnsproxy";
  version = "0.87.2";

  src = fetchFromGitHub {
    owner = "AdguardTeam";
    repo = "dnsproxy";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hiU/tjP+mHJnsNlRLHwmrs4NriXBJm5ExIo898lOf74=";
  };

  vendorHash = "sha256-vy3tV6wa8npWnYOhjNYi6gp00N65A1OXd27TycE0LOE=";

  ldflags = [
    "-s"
    "-w"
    "-X"
    "github.com/AdguardTeam/dnsproxy/internal/version.version=${finalAttrs.version}"
  ];

  # Development tool dependencies; not part of the main project
  excludedPackages = [ "internal/tools" ];

  checkFlags = [
    "-skip"
    # Require network access to public DNS resolvers
    # TestPlainDNS_Exchange_uniqueID and TestUpstream_plainDNS_fallbackToTCP are
    # flaky: startDNSServer binds TCP on a port picked for UDP and parallel
    # subtests race on it ("address already in use", "server not started")
    "^(TestExchangeParallel|TestNewUpstreamResolver_validity|TestUpstreamDNSCrypt|TestUpstreamDoTBootstrap|TestUpstreams|TestUpstreamsInvalidBootstrap|TestPlainDNS_Exchange_uniqueID|TestUpstream_plainDNS_fallbackToTCP)$"
  ];

  meta = {
    description = "Simple DNS proxy with DoH, DoT, and DNSCrypt support";
    homepage = "https://github.com/AdguardTeam/dnsproxy";
    license = lib.licenses.asl20;
    mainProgram = "dnsproxy";
  };
})
