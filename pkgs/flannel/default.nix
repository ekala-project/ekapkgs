{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule rec {
  pname = "flannel";
  version = "0.28.11";

  rev = "v${version}";

  vendorHash = "sha256-Ub1U73XxeONadVJwKJ0lDWY1EJfArVpOfCPKxT8Gpsc=";

  src = fetchFromGitHub {
    inherit rev;
    owner = "flannel-io";
    repo = "flannel";
    sha256 = "sha256-FCz16X/pBt7yQjPGVOcOtjvUNiM+7fMlHPhl5/34jPE=";
  };

  ldflags = [ "-X github.com/flannel-io/flannel/pkg/version.Version=${rev}" ];

  # e2e and functional are integration suites behind build tags (they need a
  # kind cluster, docker or etcd); without the tags they have no Go files.
  excludedPackages = [
    "e2e"
    "functional"
  ];

  # These tests create a network namespace (ns.SetUpNetlinkTest), which the
  # sandbox forbids: "Failed to create newns: operation not permitted". TestLookupExtIface adds
  # a dummy interface on the host with `sudo ip link`.
  checkFlags = [
    "-skip=^(TestRouteCache|TestV6RouteCache|TestRecreatedDeviceGetsKnownLeases|TestEnsureV4AddressOnLink|TestEnsureV6AddressOnLink|TestLookupExtIface)$"
  ];

  meta = {
    description = "Network fabric for containers, designed for Kubernetes";
    license = lib.licenses.asl20;
    homepage = "https://github.com/flannel-io/flannel";
    platforms = with lib.platforms; linux;
    mainProgram = "flannel";
  };
}
