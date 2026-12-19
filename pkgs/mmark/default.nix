{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "mmark";
  version = "2.2.52";

  src = fetchFromGitHub {
    owner = "mmarkdown";
    repo = "mmark";
    rev = "v${finalAttrs.version}";
    hash = "sha256-WjsKYL9ipsLp3I3Yd8gxEnF0d7ix9bSZ/6UkUjNnGh0=";
  };

  vendorHash = "sha256-yDX+y18BhZg3E1SMoHmRJgait3LQg5vdZweeTOh9Pjo=";

  ldflags = [
    "-s"
    "-w"
  ];

  meta = {
    description = "Powerful markdown processor in Go geared towards the IETF";
    homepage = "https://github.com/mmarkdown/mmark";
    license = lib.licenses.bsd2;
    mainProgram = "mmark";
    platforms = lib.platforms.unix;
  };
})
