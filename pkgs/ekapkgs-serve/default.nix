{
  lib,
  rustPlatform,
  fetchFromGitHub,
  protobuf,
  pkg-config,
  cmake,
  sqlite,
  zstd,
  nix,
  makeWrapper,
}:

rustPlatform.buildRustPackage {
  pname = "ekapkgs-serve";
  version = "0.1.0-unstable-2026-11-21";

  src = fetchFromGitHub {
    owner = "ekala-project";
    repo = "ekapkgs-cli";
    rev = "eee577e5714bdab7b253caf9b4d372beea9701e8";
    hash = "sha256-gRd6K+2ru9QEPBX2lAZU2i+6kK5FLtQ7WPsY4LSxJXI=";
  };

  cargoHash = "sha256-6j1u/fVZnRKMh8v/3tuOUJ8oZrA/IakOoawXW4Zrazc=";

  cargoBuildFlags = [
    "-p"
    "ekapkgs-serve"
  ];

  nativeBuildInputs = [
    protobuf
    pkg-config
    # aws-lc-sys (rustls' crypto provider) builds its bundled C sources
    cmake
    makeWrapper
  ];

  # cmake is only for aws-lc-sys; the top level is a cargo workspace
  dontUseCmakeConfigure = true;

  buildInputs = [
    sqlite
    zstd
  ];

  # The workspace tests need a nix daemon and network access
  doCheck = false;

  # The nix-store backend and key generation shell out to nix
  postFixup = ''
    wrapProgram $out/bin/ekapkgs-serve \
      --prefix PATH : ${lib.makeBinPath [ nix ]}
  '';

  meta = {
    description = "Binary cache server for ekapkgs with a negotiated substitution protocol";
    homepage = "https://github.com/ekala-project/ekapkgs-cli";
    license = lib.licenses.mpl20;
    mainProgram = "ekapkgs-serve";
    platforms = lib.platforms.linux;
  };
}
