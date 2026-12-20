{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "ginkgo";
  version = "2.39.1";

  src = fetchFromGitHub {
    owner = "onsi";
    repo = "ginkgo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-K698hKgXDso6x0MUKjI7HPZ9b0KGD1CSDHjG4Kbq3DQ=";
  };

  vendorHash = "sha256-Ib9t/dqI15PP55u94y1raBJPbjjXZHbRAM70JBcOt5Q=";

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
