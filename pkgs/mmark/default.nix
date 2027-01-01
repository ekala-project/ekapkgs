{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "mmark";
  version = "2.2.55";

  src = fetchFromGitHub {
    owner = "mmarkdown";
    repo = "mmark";
    rev = "v${finalAttrs.version}";
    hash = "sha256-GEAwqDshQc62naUs8EeYyS6U4tV8ttZ+/w3s9k8wELo=";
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
