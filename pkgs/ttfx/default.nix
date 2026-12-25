{
  lib,
  rustPlatform,
  fetchFromGitHub,
  callPackage,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ttfx";
  version = "0.5.1";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "ttfx";
    tag = "v${finalAttrs.version}";
    hash = "sha256-/cECljrthspJsg6fgWMm4QIv8V3FJLuP/pbZoRKFVAc=";
  };

  cargoHash = "sha256-xSv2a0Q1biE20cOHkSOADxFfRNYKH/1MNCA03hQX9pE=";

  postInstall = ''
    install -Dm644 LICENSE NOTICE -t "$out/share/licenses/ttfx"
  '';

  passthru.tests.smoke = callPackage ./smoke-test.nix { ttfx = finalAttrs.finalPackage; };

  meta = {
    description = "Terminal text effects for animations and screensavers";
    homepage = "https://github.com/omacom/ttfx";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "ttfx";
  };
})
