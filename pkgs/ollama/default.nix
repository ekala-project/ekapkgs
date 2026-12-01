{
  lib,
  buildGoModule,
  fetchFromGitHub,
  cmake,
  gcc,
  stdenv,
}:

buildGoModule rec {
  pname = "ollama";
  version = "0.40.19";

  src = fetchFromGitHub {
    owner = "ollama";
    repo = "ollama";
    tag = "v${version}";
    hash = "sha256-XEucojPeaE1qTlswF4S6bupHVJq7rWeaGXEXFRtvIK0=";
    fetchSubmodules = true;
  };

  vendorHash = "sha256-z3P8LkArvwCZhvi4TERMBL7nyWWaDPsaDzpXQr9MwJ0=";

  # Ollama has complex build with CGo and llama.cpp
  # For simplicity, this builds the basic CPU-only version

  ldflags = [
    "-s"
    "-w"
    "-X=github.com/ollama/ollama/version.Version=${version}"
  ];

  subPackages = [ "." ];

  meta = {
    description = "Get up and running with large language models locally";
    homepage = "https://ollama.com";
    license = lib.licenses.mit;
    mainProgram = "ollama";
    platforms = lib.platforms.unix;
  };
}
