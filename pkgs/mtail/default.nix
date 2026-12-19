{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
}:

buildGoModule (finalAttrs: {
  pname = "mtail";
  version = "3.5.0";

  src = fetchFromGitHub {
    owner = "jaqx0r";
    repo = "mtail";
    tag = "v${finalAttrs.version}";
    hash = "sha256-2GG6brbUXkpKApNhTavJJj/TQ0GNaj8QlyFTeAUtWqs=";
  };

  proxyVendor = true;

  vendorHash = "sha256-r0R9QfuJZezeMFA+p3jkO+QYNpXwFzzbRLigaPqT1c4=";

  ldflags = [
    "-X=main.Branch=main"
    "-X=main.Version=${finalAttrs.version}"
    "-X=main.Revision=${finalAttrs.src.rev}"
  ];

  # fails on darwin with: write unixgram -> <tmpdir>/rsyncd.log: write: message too long
  doCheck = !stdenv.hostPlatform.isDarwin;

  checkFlags = [
    # can only be executed under bazel
    "-skip=TestExecMtail"
  ];

  meta = {
    description = "Tool for extracting metrics from application logs";
    homepage = "https://github.com/jaqx0r/mtail";
    license = lib.licenses.asl20;
    mainProgram = "mtail";
    platforms = lib.platforms.unix;
  };
})
