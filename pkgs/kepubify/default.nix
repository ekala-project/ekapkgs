{
  lib,
  fetchFromGitHub,
  buildGoModule,
}:

buildGoModule (finalAttrs: {
  pname = "kepubify";
  version = "5.1.0";

  src = fetchFromGitHub {
    owner = "pgaskin";
    repo = "kepubify";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Xqf774GNMi/WkTLUS8mWUP0yuhcAF31+4bknQBVlPfw=";
  };

  vendorHash = "sha256-M4mZJmh+qVTJyoHSpNgjBJFwQhQf+w3/hZ8N/Ebe8gU=";

  ldflags = [
    "-s"
    "-w"
    "-X github.com/pgaskin/kepubify/v5/internal.Version=v${finalAttrs.version}"
  ];

  # js/src is a GOOS=js WebAssembly build and website is a standalone build script
  excludedPackages = [
    "js"
    "website"
  ];

  meta = {
    description = "EPUB to KEPUB converter";
    homepage = "https://pgaskin.net/kepubify";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
  };
})
