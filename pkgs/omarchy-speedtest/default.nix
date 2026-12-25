{
  lib,
  buildGoModule,
  fetchFromGitHub,
  callPackage,
}:

buildGoModule (finalAttrs: {
  pname = "omarchy-speedtest";
  version = "0.2.4";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "omarchy-speedtest";
    tag = "v${finalAttrs.version}";
    hash = "sha256-SOqWzqX9PjTtFrWEmVCtsW1nASETL5W9WQ3CUE5HNrs=";
  };

  vendorHash = null;

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  # Omarchy's omarchy-network-speedtest calls the client from its libexec path.
  postInstall = ''
    install -Dm755 "$out/bin/omarchy-speedtest" "$out/lib/omarchy/speedtest"
    install -Dm644 LICENSE "$out/share/licenses/omarchy-speedtest/LICENSE"
  '';

  passthru.tests.smoke = callPackage ./smoke-test.nix {
    omarchy-speedtest = finalAttrs.finalPackage;
  };

  meta = {
    description = "Network speed test client used by Omarchy";
    homepage = "https://github.com/omacom/omarchy-speedtest";
    license = lib.licenses.mit;
    mainProgram = "omarchy-speedtest";
    platforms = lib.platforms.linux;
  };
})
