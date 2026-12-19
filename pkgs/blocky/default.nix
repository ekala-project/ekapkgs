{
  buildGoModule,
  fetchFromGitHub,
  lib,
}:

buildGoModule (finalAttrs: {
  pname = "blocky";
  version = "0.38.0";

  src = fetchFromGitHub {
    owner = "0xERR0R";
    repo = "blocky";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Yoedg9NfcXh8LBgyH3/StQpRcJ0jyg4K3s6UYUKGrDs=";
  };

  vendorHash = "sha256-ChGbzXzI8GTOO2/1v/3X63zzENo3aHbNukGv/fRaCQM=";

  # The e2e suite starts blocky and its dependencies in containers
  # (testcontainers), which needs Docker.
  excludedPackages = [ "e2e" ];

  ldflags = [
    "-s"
    "-w"
    "-X github.com/0xERR0R/blocky/util.Version=${finalAttrs.version}"
  ];

  passthru.tests = { };

  meta = {
    description = "Fast and lightweight DNS proxy as ad-blocker for local network with many features";
    homepage = "https://0xerr0r.github.io/blocky";
    changelog = "https://github.com/0xERR0R/blocky/releases";
    license = lib.licenses.asl20;
    mainProgram = "blocky";
    platforms = lib.platforms.unix;
  };
})
