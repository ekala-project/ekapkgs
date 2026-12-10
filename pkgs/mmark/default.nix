{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "mmark";
  version = "2.2.49";

  src = fetchFromGitHub {
    owner = "mmarkdown";
    repo = "mmark";
    rev = "v${finalAttrs.version}";
    hash = "sha256-7n8iLTH8a6vKvQHcvbbUjfKtRmEKt5LEDemHVIV+U4M=";
  };

  vendorHash = "sha256-+F82icWmwBI9nMkyOzgHfsdGPgFZCckN3ic39B/3zkM=";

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
