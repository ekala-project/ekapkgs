{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "ginkgo";
  version = "2.41.2";

  src = fetchFromGitHub {
    owner = "onsi";
    repo = "ginkgo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9flt76mIb1RbReeacbNjzLJar16j7r+bhReyUp+/5aA=";
  };

  vendorHash = "sha256-B3T1g6w35JKNXU600sD1c2dAIWvMBaUa8xtbCznjERU=";

  # The watch DeltaTracker specs run go list in scratch modules without a
  # vendor directory; the main module still builds vendored by default.
  preCheck = ''
    export GOFLAGS="''${GOFLAGS//-mod=vendor/}"
  '';

  excludedPackages = [
    "integration"
    "types"
  ];

  meta = {
    homepage = "https://onsi.github.io/ginkgo/";
    changelog = "https://github.com/onsi/ginkgo/blob/master/CHANGELOG.md";
    description = "Modern Testing Framework for Go";
    mainProgram = "ginkgo";
    license = lib.licenses.mit;
  };
})
