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
  version = "0.40.25";

  src = fetchFromGitHub {
    owner = "ollama";
    repo = "ollama";
    tag = "v${version}";
    hash = "sha256-oLco1kukcbqOFHXA2uEacrK2PgUupjJYtIL3f1gjLSw=";
    fetchSubmodules = true;
  };

  vendorHash = "sha256-93XlKHCiJzDgj+9uxvLzKrIjhVRx4c/Vtw6ksbQv6gk=";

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
