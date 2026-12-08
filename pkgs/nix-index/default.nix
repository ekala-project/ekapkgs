{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  curl,
  sqlite,
  nix,
  makeShellWrapper,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nix-index";
  version = "0.1.12";

  src = fetchFromGitHub {
    owner = "nix-community";
    repo = "nix-index";
    tag = "v${finalAttrs.version}";
    hash = "sha256-PlKiItMXd3vvJ+cJ++qkv1x+/NLnJOfL8I6TiVue0eM=";
  };

  cargoHash = "sha256-5dc7AazqAnI0wwLTUS5slAP45cwJQMSVRYg6SBlnOao=";

  nativeBuildInputs = [
    pkg-config
    makeShellWrapper
  ];

  buildInputs = [
    openssl
    curl
    sqlite
  ];

  postInstall = ''
    substituteInPlace command-not-found.sh \
      --subst-var out
    install -Dm555 command-not-found.sh -t $out/etc/profile.d
    wrapProgram $out/bin/nix-index \
      --prefix PATH : ${lib.makeBinPath [ nix ]}
    wrapProgram $out/bin/nix-locate \
      --prefix PATH : ${lib.makeBinPath [ nix ]}
  '';

  meta = {
    description = "Files database for nixpkgs";
    homepage = "https://github.com/nix-community/nix-index";
    license = lib.licenses.bsd3;
    mainProgram = "nix-index";
    platforms = lib.platforms.unix;
  };
})
