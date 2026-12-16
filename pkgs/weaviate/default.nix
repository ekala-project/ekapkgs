{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "weaviate";
  version = "1.41.3";

  src = fetchFromGitHub {
    owner = "weaviate";
    repo = "weaviate";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ec0yZCB9dmg7CST6oOGH17+WWLZ+vvPzussF33RRvVk=";
  };

  vendorHash = "sha256-qyBCFsfxB/d/9eg50HkuS7D5H0myzQfmIa0Y24LWCuU=";

  subPackages = [ "cmd/weaviate-server" ];

  ldflags = [
    "-w"
    "-extldflags"
    "-static"
  ];

  postInstall = ''
    ln -s $out/bin/weaviate-server $out/bin/weaviate
  '';

  meta = {
    description = "ML-first vector search engine";
    homepage = "https://github.com/weaviate/weaviate";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
    mainProgram = "weaviate";
  };
})
