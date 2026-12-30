{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "ginkgo";
  version = "2.41.1";

  src = fetchFromGitHub {
    owner = "onsi";
    repo = "ginkgo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-T/x/hHwKs7zHt+LqAacknZfBTaV6RB0ELjUAS6Ryyhc=";
  };

  vendorHash = "sha256-CRtLjxm/EIlRHIOxinsHkSFQlB00jfoBj9QzvteLsqw=";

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
