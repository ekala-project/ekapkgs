{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:
buildGoModule (finalAttrs: {
  pname = "lsh";
  version = "1.10.2";

  src = fetchFromGitHub {
    owner = "latitudesh";
    repo = "cli";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-ORvOYs+X/6HZQ0WM01Ma9pE20gogF2Z2mkgX7fA+Khs=";
  };

  vendorHash = "sha256-hAwtH+PDF4GouSjv9yHyElEU4nqdGKdCRmcHVDXLh9Y=";

  subPackages = [ "." ];

  meta = {
    changelog = "https://github.com/latitudesh/cli/releases/tag/v${finalAttrs.version}";
    description = "Command-Line Interface for Latitude.sh";
    homepage = "https://github.com/latitudesh/cli";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
})
