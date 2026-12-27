{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  perl,
  makeWrapper,
  openssl,
  sqlite,
  cachix,
  nix,
  git,
  gh,
  iets,
  tar,
  xz,
  coreutils,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "ekapkgs-update";
  version = "0.1.0-unstable-2026-12-19";

  src = fetchFromGitHub {
    owner = "ekala-project";
    repo = "ekapkgs-update";
    rev = "948cb8fd19afdbee738e0143baaa29f36b9c87ac";
    hash = "sha256-QsvYMfQntc+Xu6ne39UIESCTA85SyddG+Dsoc8mADBE=";
  };

  cargoHash = "sha256-p8/N05c8NsKc9Lmljv+iA8h0w2YtNUWQs4S1xhnD9Xc=";

  # Only the CLI; the workspace also holds the ekapkgs-update-web server.
  cargoBuildFlags = [
    "-p"
    "ekapkgs-update"
  ];
  cargoTestFlags = finalAttrs.cargoBuildFlags;

  nativeBuildInputs = [
    perl
    pkg-config
    makeWrapper
  ];

  buildInputs = [
    openssl
    sqlite
  ];

  # The tools it shells out to have to be on PATH when it runs as a service.
  postFixup = ''
    wrapProgram $out/bin/ekapkgs-update \
      --prefix PATH : ${
        lib.makeBinPath [
          cachix
          nix
          git
          gh
          iets
          tar
          xz
          coreutils
        ]
      }
  '';

  meta = {
    description = "Automated package update tool for ekapkgs and similar Nix package sets";
    homepage = "https://github.com/ekala-project/ekapkgs-update";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
    mainProgram = "ekapkgs-update";
  };
})
