{
  lib,
  stdenv,
  # TODO(ekapkgs): support darwin
  # darwin,
  fetchFromGitHub,
  fetchurl,
  libusb1,
  perl,
  pkg-config,
  rustPlatform,
}:

let
  # The `tempo-chainspec` git dependency's build script reads network identity
  # files from its repository root, which cargo vendoring does not keep. The
  # rev must match the tempo git rev in foundry's Cargo.lock.
  tempoRev = "9634fed25ed0b19d7d7680c949a1706181a4086f";
  fetchTempoIdentity =
    network: hash:
    fetchurl {
      url = "https://raw.githubusercontent.com/tempoxyz/tempo/${tempoRev}/${network}-network-identity.json";
      inherit hash;
    };
  tempoMainnetIdentity = fetchTempoIdentity "mainnet" "sha256-XZakmOuroaTfsx9N4yDDMjqktcqyCd7F9wW3HtxyWkU=";
  tempoTestnetIdentity = fetchTempoIdentity "testnet" "sha256-wIVvzfPgpguSaTZjnLnFfGGaLrJQdlE+aNVn35x2KpU=";
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "foundry";
  version = "1.10.0";

  src = fetchFromGitHub {
    owner = "foundry-rs";
    repo = "foundry";
    tag = "v${finalAttrs.version}";
    hash = "sha256-9k+78ednqFo8/rdGDOWqS8Y+eZ/6kxFd5Ojit/pjeJM=";
  };

  cargoHash = "sha256-LBhRrQ1N6ygZZ6hApX+WOtZmKypmO95fOThIo+tyZks=";

  strictDeps = true;

  nativeBuildInputs = [
    # `sha3-asm`'s build script runs cryptogams perl scripts to generate
    # Keccak assembly, so perl must be available at build time.
    perl
    pkg-config
  ]
  # TODO(ekapkgs): support darwin
  # ++ lib.optionals stdenv.hostPlatform.isDarwin [ darwin.DarwinTools ];
  ;

  buildInputs = lib.optionals stdenv.hostPlatform.isDarwin [ libusb1 ];

  # The build script searches the vendored crate's ancestors, which include
  # $NIX_BUILD_TOP.
  preBuild = ''
    cp ${tempoMainnetIdentity} "$NIX_BUILD_TOP/mainnet-network-identity.json"
    cp ${tempoTestnetIdentity} "$NIX_BUILD_TOP/testnet-network-identity.json"
  '';

  # Tests are run upstream, and many perform I/O
  # incompatible with the nix build sandbox.

  env = {
    # The build script in `crates/common/build.rs` uses vergen to embed
    # `git describe` / SHA output, but the GitHub source tarball has no `.git`
    # directory. Pre-set the values so vergen reuses them instead of shelling
    # out to git.
    VERGEN_GIT_SHA = finalAttrs.src.rev;
    VERGEN_GIT_DESCRIBE = "v${finalAttrs.version}";

    SVM_RELEASES_LIST_JSON =
      if stdenv.hostPlatform.isDarwin then
        # Confusingly, these are universal binaries, not amd64.
        # See: https://github.com/ethereum/solidity/issues/12291#issuecomment-1974771433
        "${./svm-lists/macosx-amd64.json}"
      else
        "${./svm-lists/linux-amd64.json}";
  };

  meta = {
    homepage = "https://github.com/foundry-rs/foundry";
    description = "Portable, modular toolkit for Ethereum application development written in Rust";
    changelog = "https://github.com/foundry-rs/foundry/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = with lib.licenses; [
      asl20
      mit
    ];
    platforms = lib.platforms.unix;
  };
})
