{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "yaegi";
  version = "0.16.3";

  src = fetchFromGitHub {
    owner = "traefik";
    repo = "yaegi";
    tag = "v${finalAttrs.version}";
    hash = "sha256-AzWlp2yiDRdChmm72qUqDGzm09xVHcOZYHpS1tY/YR0=";
  };

  vendorHash = null;

  subPackages = [
    "cmd/yaegi"
  ];

  ldflags = [
    "-s"
    "-w"
    "-X=main.version=${finalAttrs.version}"
  ];

  # yaegi v2 is an experimental rewrite with a different module path and CLI; track v0
  passthru.ekapkgs-update.version-regex = "^v(0\\.[0-9]+\\.[0-9]+)$";

  meta = {
    description = "Go interpreter";
    mainProgram = "yaegi";
    homepage = "https://github.com/traefik/yaegi";
    changelog = "https://github.com/traefik/yaegi/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
  };
})
