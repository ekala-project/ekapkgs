{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "weaviate";
  version = "1.41.1";

  src = fetchFromGitHub {
    owner = "weaviate";
    repo = "weaviate";
    tag = "v${finalAttrs.version}";
    hash = "sha256-5q6/euxre18NJJspfeaY8cH23J2Ova9BG9AdN3xnFeA=";
  };

  vendorHash = "sha256-jfEiEkMu+v+cWxUwqfTpxtqEQB4kzLhrSh1DVny58rY=";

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
