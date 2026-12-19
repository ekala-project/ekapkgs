{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "livekit";
  version = "1.14.0";

  src = fetchFromGitHub {
    owner = "livekit";
    repo = "livekit";
    tag = "v${finalAttrs.version}";
    hash = "sha256-D1KKSnkfSazhBE6Ew/1rEDe4jz2ogz+BT7/f16pLyBE=";
  };

  vendorHash = "sha256-8yo4zfZ9RddZEv2MW9wV2OMWQ9n+u1au8lMG97/njOI=";

  subPackages = [ "cmd/server" ];

  postInstall = ''
    mv $out/bin/server $out/bin/livekit-server
  '';

  meta = {
    description = "End-to-end stack for WebRTC. SFU media server and SDKs";
    homepage = "https://livekit.io/";
    license = lib.licenses.asl20;
    mainProgram = "livekit-server";
    platforms = lib.platforms.unix;
  };
})
