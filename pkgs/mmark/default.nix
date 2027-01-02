{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "mmark";
  version = "2.2.56";

  src = fetchFromGitHub {
    owner = "mmarkdown";
    repo = "mmark";
    rev = "v${finalAttrs.version}";
    hash = "sha256-8ZGArgJPUHnU83HUU35T+8j5JLjg30LJQfrAFHElmW8=";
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
  };
})
