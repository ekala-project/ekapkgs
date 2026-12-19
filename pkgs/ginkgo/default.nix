{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "ginkgo";
  version = "2.36.0";

  src = fetchFromGitHub {
    owner = "onsi";
    repo = "ginkgo";
    tag = "v${finalAttrs.version}";
    hash = "sha256-JYhdgI9Z/sdBf1Y/2qNHO3+megRYHXIf8zjM3E/4hnY=";
  };

  vendorHash = "sha256-3O1B4suAk4tq4D6r2qI9IkiaITd0PvVBj78xrbIDHZ8=";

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
    platforms = lib.platforms.unix;
  };
})
