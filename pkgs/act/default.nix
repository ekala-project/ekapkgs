{
  lib,
  fetchFromGitHub,
  buildGoModule,
}:

buildGoModule (finalAttrs: {
  pname = "act";
  version = "0.2.99";

  src = fetchFromGitHub {
    owner = "nektos";
    repo = "act";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tXfxzDtd45TRNv+sOxyQ3otPAKJu1siuBA9Zy5C+sIw=";
  };

  vendorHash = "sha256-qxR/rveiXZAqtQfapqtcW81QlJxvQdn+Hv3VGpcSPyA=";

  ldflags = [
    "-s"
    "-w"
    "-X main.version=${finalAttrs.version}"
  ];

  # cmd tests create the config directory under $HOME
  preCheck = ''
    export HOME=$(mktemp -d)
  '';

  meta = {
    description = "Run your GitHub Actions locally";
    mainProgram = "act";
    homepage = "https://github.com/nektos/act";
    changelog = "https://github.com/nektos/act/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
  };
})
