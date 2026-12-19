{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "flarectl";
  version = "0.119.0";

  src = fetchFromGitHub {
    owner = "cloudflare";
    repo = "cloudflare-go";
    tag = "v${finalAttrs.version}";
    hash = "sha256-H8B2Dux12bfN0Espwdn051uBOqDA1881w2M70F22zzE=";
  };

  vendorHash = "sha256-f+bNNwbTj348JJJLST2j7h8/A79qzvGlf8MjldVvtGU=";

  subPackages = [ "cmd/flarectl" ];

  ldflags = [
    "-s"
    "-w"
  ];

  # cloudflare-go v1+ is a rewritten SDK that no longer ships cmd/flarectl; stay on v0
  passthru.ekapkgs-update.version-regex = "^v(0\\.[0-9]+\\.[0-9]+)$";

  meta = {
    description = "CLI application for interacting with a Cloudflare account";
    homepage = "https://github.com/cloudflare/cloudflare-go";
    changelog = "https://github.com/cloudflare/cloudflare-go/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.bsd3;
    mainProgram = "flarectl";
    platforms = lib.platforms.unix;
  };
})
