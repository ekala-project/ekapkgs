{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "omarchy-speedtest";
  version = "0.2.5";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "omarchy-speedtest";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xRHMeExjX5HSc2zQZ426sSsVL3V2j+Ug+9DnJbWqs+s=";
  };

  vendorHash = null;

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  postInstall = ''
    install -Dm755 "$out/bin/omarchy-speedtest" "$out/lib/omarchy/speedtest"
    install -Dm644 LICENSE "$out/share/licenses/omarchy-speedtest/LICENSE"
  '';

  meta = {
    description = "Omarchy's network speed test client";
    homepage = "https://github.com/omacom/omarchy-speedtest";
    license = lib.licenses.mit;
    mainProgram = "omarchy-speedtest";
    platforms = lib.platforms.linux;
  };
})
