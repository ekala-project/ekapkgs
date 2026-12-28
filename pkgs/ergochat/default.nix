{
  buildGoModule,
  fetchFromGitHub,
  lib,
}:

buildGoModule (finalAttrs: {
  pname = "ergo";
  version = "2.19.3";

  src = fetchFromGitHub {
    owner = "ergochat";
    repo = "ergo";
    tag = "v${finalAttrs.version}";
    sha256 = "sha256-K6TAKtQerOrOXnDCgIn7KPw+dY2MosMr5Xs+8/k+I78=";
  };

  vendorHash = null;

  meta = {
    changelog = "https://github.com/ergochat/ergo/blob/v${finalAttrs.version}/CHANGELOG.md";
    description = "Modern IRC server (daemon/ircd) written in Go";
    mainProgram = "ergo";
    homepage = "https://github.com/ergochat/ergo";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
})
