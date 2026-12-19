{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:

let
  # A list of binaries to put into separate outputs
  bins = [
    "geth"
  ];

in
buildGoModule (finalAttrs: {
  pname = "go-ethereum";
  version = "1.17.11";

  src = fetchFromGitHub {
    owner = "ethereum";
    repo = "go-ethereum";
    tag = "v${finalAttrs.version}";
    hash = "sha256-0RFIawnGas1UUgZ6PlLAuQ4fnKuzuh+hoUBbsqjlfRc=";
  };

  proxyVendor = true;

  vendorHash = "sha256-OUrjDuHqAReKTue35JXOfAx/y8cTEvQSXSrhuGSADnE=";

  outputs = [ "out" ] ++ bins;

  # Move binaries to separate outputs and symlink them back to $out
  postInstall = lib.concatStringsSep "\n" (
    map (
      bin:
      "mkdir -p \$${bin}/bin && mv $out/bin/${bin} \$${bin}/bin/ && ln -s \$${bin}/bin/${bin} $out/bin/"
    ) bins
  );

  subPackages = [
    "cmd/abidump"
    "cmd/abigen"
    "cmd/blsync"
    "cmd/devp2p"
    "cmd/era"
    "cmd/ethkey"
    "cmd/evm"
    "cmd/geth"
    "cmd/rlpdump"
    "cmd/utils"
  ];

  # Following upstream: https://github.com/ethereum/go-ethereum/blob/v1.11.6/build/ci.go#L218
  tags = [ "urfave_cli_no_docs" ];

  meta = {
    homepage = "https://geth.ethereum.org/";
    description = "Official golang implementation of the Ethereum protocol";
    license = with lib.licenses; [
      lgpl3Only
      gpl3Only
    ];
    mainProgram = "geth";
    platforms = lib.platforms.unix;
  };
})
